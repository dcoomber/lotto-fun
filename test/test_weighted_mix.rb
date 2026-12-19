require_relative 'test_helper'
require_relative '../app/lib/weighted_mix'

class TestWeightedMixSlices < Minitest::Test
  # One number from a pool of 10 needs 20 draws for two appearances per ball.
  def test_uses_as_many_slices_as_the_history_supports
    { 0 => [0], 39 => [39], 40 => [20, 20], 61 => [20, 20, 21], 80 => [20] * 4 }.each do |draws, sizes|
      assert_equal sizes, slice_sizes([[1]] * draws, 1..10), "with #{draws} draws"
    end
  end

  def test_never_uses_more_than_four_slices
    assert_equal [250] * 4, slice_sizes([[1]] * 1000, 1..10)
  end

  def test_rounds_the_draws_needed_up
    # 2 * 52 / 6 is 17.3, so two slices need 36 draws.
    assert_equal [35], slice_sizes([[1, 2, 3, 4, 5, 6]] * 35, 1..52)
    assert_equal [18, 18], slice_sizes([[1, 2, 3, 4, 5, 6]] * 36, 1..52)
  end

  def test_keeps_the_oldest_draws_first
    assert_equal [[[1], [1], [1], [1]], [[2], [2], [2], [2]]], WeightedMix.slices([[1]] * 4 + [[2]] * 4, 1..2)
  end

  private

  def slice_sizes(draws, pool)
    WeightedMix.slices(draws, pool).map(&:size)
  end
end

class TestWeightedMixWeights < Minitest::Test
  # Three slices of 8 draws from a pool of 4, so the average is 2 per slice.
  #   ball 1: 5, 2, 0 - cooled off
  #   ball 2: 0, 2, 5 - newly common
  #   ball 3: 3, 3, 3 - always common
  #   ball 4: 0, 1, 0 - never common
  DRAWS = [[1] * 5 + [3] * 3, [1] * 2 + [2] * 2 + [3] * 3 + [4], [2] * 5 + [3] * 3].flatten.map { |ball| [ball] }.freeze

  def test_favouring_older_counts_what_has_cooled_off
    assert_equal({ 1 => 10.0, 2 => 4.0, 3 => 2.0, 4 => 1.0 }, WeightedMix.weights(DRAWS, 1..4, favour: :older))
  end

  def test_favouring_newer_is_the_same_with_time_reversed
    assert_equal({ 1 => 4.0, 2 => 10.0, 3 => 2.0, 4 => 1.0 }, WeightedMix.weights(DRAWS, 1..4, favour: :newer))
    assert_equal WeightedMix.weights(DRAWS.reverse, 1..4, favour: :older), WeightedMix.weights(DRAWS, 1..4, favour: :newer)
  end

  def test_age_makes_no_difference_with_a_single_slice
    draws = [[1], [1], [1], [2]]
    expected = { 1 => 3.0, 2 => 1.0, 3 => 1.0, 4 => 1.0 }

    assert_equal expected, WeightedMix.weights(draws, 1..4, favour: :older)
    assert_equal expected, WeightedMix.weights(draws, 1..4, favour: :newer)
  end

  def test_rejects_an_unknown_favour
    assert_raises(ArgumentError) { WeightedMix.weights(DRAWS, 1..4, favour: :oldest) }
  end
end

class TestWeightedMixPick < Minitest::Test
  DRAWS = Array.new(60) { |i| [i % 10 + 1, (i + 3) % 10 + 1] }.freeze

  def test_stays_the_same_until_there_is_a_new_draw
    assert_equal pick(DRAWS), pick(DRAWS.map(&:dup))

    # A single new draw can give the same numbers by chance, but not ten in a row.
    later = (1..10).map { |extra| pick(DRAWS + [[1, 2]] * extra) }
    assert_operator later.uniq.size, :>, 1
  end

  def test_each_line_has_its_own_random_sequence
    # With no history every ball weighs the same, so only the sequence differs.
    refute_equal pick([], favour: :older), pick([], favour: :newer)
  end

  def test_picks_different_balls_from_the_pool
    picks = pick(DRAWS)

    assert_equal 5, picks.uniq.size
    assert_empty picks - (1..50).to_a
  end

  def test_never_picks_more_balls_than_there_are
    assert_equal [1, 2, 3], WeightedMix.pick([[1], [2]], 1..3, 5, favour: :older).sort
  end

  def test_heavier_balls_are_picked_more_often
    random = Random.new(1)
    picked = Array.new(10_000) { WeightedMix.raffle({ 1 => 6.0, 2 => 3.0, 3 => 1.0 }, 1, random) }.flatten.tally

    assert_in_delta 6000, picked[1], 200
    assert_in_delta 3000, picked[2], 200
    assert_in_delta 1000, picked[3], 200
  end

  private

  def pick(draws, favour: :older)
    WeightedMix.pick(draws, 1..50, 5, favour: favour)
  end
end
