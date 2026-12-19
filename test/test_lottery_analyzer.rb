require_relative 'test_helper'

class TestRankBalls < Minitest::Test
  def test_most_drawn_balls_rank_first
    assert_equal [7, 3, 9], LotteryAnalyzer.rank_balls([9, 7, 7, 3, 3, 7], [3, 7, 9])
  end

  def test_undrawn_balls_rank_last_with_ties_by_ball_number
    assert_equal [3, 1, 2], LotteryAnalyzer.rank_balls([3], 1..3)
  end
end

class TestGeneratePredictions < Minitest::Test
  def test_empty_input_returns_empty_picks
    expected = { most: [], median: [], least: [], mix: [] }
    assert_equal expected, LotteryAnalyzer.generate_predictions([], 6)
  end

  def test_picks_from_ranked_balls
    ranked_balls = (1..10).to_a.reverse

    predictions = LotteryAnalyzer.generate_predictions(ranked_balls, 6)

    assert_equal [10, 9, 8, 7, 6, 5], predictions[:most]
    assert_equal [8, 7, 6, 5, 4, 3], predictions[:median]
    assert_equal [6, 5, 4, 3, 2, 1], predictions[:least]
    assert_equal [8, 7, 6, 5, 4, 3], predictions[:mix]
  end

  def test_never_picks_more_numbers_than_available
    ranked_balls = [3, 2, 1]

    predictions = LotteryAnalyzer.generate_predictions(ranked_balls, 5)

    predictions.each_value do |picks|
      assert_operator picks.size, :<=, 3
    end
    assert_equal [3, 2, 1], predictions[:most]
  end

  def test_mix_contains_no_duplicates
    ranked_balls = (1..10).to_a.reverse

    predictions = LotteryAnalyzer.generate_predictions(ranked_balls, 6)

    assert_equal predictions[:mix].uniq, predictions[:mix]
  end

  def test_mix_of_one_is_the_least_drawn_ball
    assert_equal [1], LotteryAnalyzer.generate_predictions((1..10).to_a.reverse, 1)[:mix]
  end

  def test_mix_of_two_is_the_most_and_least_drawn_balls
    assert_equal [10, 1], LotteryAnalyzer.generate_predictions((1..10).to_a.reverse, 2)[:mix].sort.reverse
  end
end
