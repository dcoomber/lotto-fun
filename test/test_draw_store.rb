require 'tmpdir'
require_relative 'test_helper'
require_relative '../app/lib/draw_store'

class TestDrawStore < Minitest::Test
  GAME = { name: 'Game', balls: 2, pool: 1..9, special: 'lucky stars', special_balls: 2, special_pool: 1..5 }.freeze

  FIRST = Draw.new(9, '2026-12-01', 1, [7, 3], [4, 1])
  SECOND = Draw.new(10, '2026-12-04', 1, [1, 2], [3, 5])
  SECOND_ROUND_TWO = Draw.new(10, '2026-12-04', 2, [8, 9], [1, 2])

  def setup
    @dir = Dir.mktmpdir
    @store = DrawStore.new(File.join(@dir, 'uk', 'game.csv'), GAME)
  end

  def teardown
    FileUtils.remove_entry(@dir)
  end

  def test_has_no_draws_before_any_are_saved
    assert_empty @store.draws
  end

  def test_saves_draws_oldest_first
    assert_equal 3, @store.add([SECOND_ROUND_TWO, SECOND, FIRST])

    assert_equal <<~CSV, File.read(@store.path)
      draw,date,round,ball1,ball2,lucky_stars1,lucky_stars2
      9,2026-12-01,1,7,3,4,1
      10,2026-12-04,1,1,2,3,5
      10,2026-12-04,2,8,9,1,2
    CSV
    assert_equal [FIRST, SECOND, SECOND_ROUND_TWO], @store.draws
    assert_equal ['game.csv'], Dir.children(File.dirname(@store.path))
  end

  def test_keeps_draws_that_the_site_no_longer_shows
    @store.add([FIRST])

    assert_equal 1, @store.add([SECOND])
    assert_equal [FIRST, SECOND], @store.draws
  end

  def test_does_not_add_the_same_draw_twice
    @store.add([FIRST])

    assert_equal 0, @store.add([FIRST])
    assert_equal [FIRST], @store.draws
  end

  def test_ignores_the_order_of_the_balls
    @store.add([FIRST])
    reordered = Draw.new(9, '2026-12-01', 1, [3, 7], [1, 4])

    assert_equal 1, @store.add([reordered, SECOND])
    assert_equal [FIRST, SECOND], @store.draws
  end

  def test_finds_missing_draws
    assert_empty @store.missing

    @store.add([FIRST, SECOND, SECOND_ROUND_TWO])
    assert_empty @store.missing

    @store.add([Draw.new(13, '2026-12-15', 1, [1, 2], [3, 5])])
    assert_equal [11, 12], @store.missing
  end

  def test_rejects_changed_draws_without_touching_the_file
    @store.add([FIRST])
    changed = FIRST.dup.tap { |draw| draw.main = [7, 4] }

    error = assert_raises(HistoryError) { @store.add([changed, SECOND]) }
    assert_match(/draw 9 on the site does not match/, error.message)
    assert_equal [FIRST], @store.draws
  end

  def test_rejects_damaged_files
    @store.add([FIRST])
    good = File.read(@store.path)

    ["nonsense\n", good.sub('7,3', '7,99'), good.sub('7,3', '7'), good.sub('2026-12-01', 'x'), "#{good}<<<<<<< HEAD\n"].each do |bad|
      File.write(@store.path, bad)
      assert_raises(HistoryError, bad) { @store.draws }
    end
  end
end
