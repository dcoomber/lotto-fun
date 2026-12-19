require_relative 'test_helper'
require_relative '../app/lib/regions/uk'

class TestUK < Minitest::Test
  LOTTO, EUROMILLIONS, POWERBALL, SET_FOR_LIFE, THUNDERBALL = Regions::UK::GAMES

  def test_counts_both_lotto_rounds
    history = Regions::UK.parse_history(LOTTO, fixture('uk/lotto.html'))

    assert_equal 6, history.size
    assert_equal Draw.new(3232, '2026-12-12', 1, [11, 15, 21, 25, 38, 52], [45]), history[0]
    assert_equal Draw.new(3232, '2026-12-12', 2, [4, 28, 32, 48, 50, 55], [11]), history[1]
  end

  def test_parses_euromillions_draws
    history = Regions::UK.parse_history(EUROMILLIONS, fixture('uk/euromillions.html'))

    assert_equal 3, history.size
    assert_equal Draw.new(2007, '2026-12-15', 1, [11, 19, 25, 43, 50], [2, 6]), history.first
  end

  def test_parses_powerball_draws
    history = Regions::UK.parse_history(POWERBALL, fixture('uk/powerball.html'))

    assert_equal 3, history.size
    assert_equal Draw.new(63, '2026-12-15', 1, [1, 2, 49, 55, 56], [11]), history.first
  end

  def test_parses_set_for_life_draws
    history = Regions::UK.parse_history(SET_FOR_LIFE, fixture('uk/set-for-life.html'))

    assert_equal 3, history.size
    assert_equal Draw.new(809, '2026-12-14', 1, [1, 3, 6, 7, 10], [8]), history.first
  end

  def test_parses_thunderball_draws
    history = Regions::UK.parse_history(THUNDERBALL, fixture('uk/thunderball.html'))

    assert_equal 3, history.size
    assert_equal Draw.new(4026, '2026-12-15', 1, [14, 26, 28, 29, 31], [4]), history.first
  end

  def test_skips_draws_without_results
    html = page([{ 'drawNo' => 2, 'drawnNumbers' => nil }, result([1, 2, 3, 4, 5, 6])])

    assert_equal 1, Regions::UK.parse_history(LOTTO, html).size
  end

  def test_brackets_and_quotes_in_strings_do_not_confuse_the_parser
    html = page([result([1, 2, 3, 4, 5, 6]).merge('note' => 'a ] "quoted" [ \\ note'), result([7, 8, 9, 10, 11, 12])])

    assert_equal 2, Regions::UK.parse_history(LOTTO, html).size
  end

  def test_rejects_unexpected_numbers
    [[1, 2, 3, 4, 5, 60], [1, 2, 3, 4, 5], [1, 2, 3, 4, 5, '6'], [1, 2, 3, 4, 5, 5], nil].each do |numbers|
      assert_history_error(/unexpected numbers in draw 1/) { Regions::UK.parse_history(LOTTO, page([result(numbers)])) }
    end
    assert_history_error(/unexpected numbers/) do
      Regions::UK.parse_history(EUROMILLIONS, page([result([1, 2, 3, 4, 5], [1, 13])]))
    end
  end

  def test_rejects_unexpected_draw_formats
    draw = result([1, 2, 3, 4, 5, 6])
    [1, nil, draw.merge('drawnNumbers' => [1, 2]), draw.merge('drawnNumbers' => { 'drawnNumbers' => [1, 2] })].each do |bad|
      assert_history_error(/unexpected draw format/) { Regions::UK.parse_history(LOTTO, page([bad])) }
    end
  end

  def test_rejects_unusable_pages
    assert_history_error(/not found/) { Regions::UK.parse_history(LOTTO, '<!DOCTYPE html>') }
    assert_history_error(/no draws found/) { Regions::UK.parse_history(LOTTO, page([])) }
  end

  private

  def assert_history_error(message, &block)
    assert_match message, assert_raises(HistoryError, &block).message
  end

  def result(primary, secondary = [7])
    numbers = { 'primaryNumbers' => primary, 'secondaryNumbers' => secondary }
    { 'drawNo' => 1, 'drawDate' => '2026-12-12T20:00:00.000Z', 'drawnNumbers' => { 'drawnNumbers' => numbers, 'drawnNumbersAdditional' => nil } }
  end

  def page(results)
    data = JSON.generate('drawResultsData' => { 'drawResults' => results })
    "<script>self.__next_f.push([1,#{JSON.generate(data)}])</script>"
  end
end
