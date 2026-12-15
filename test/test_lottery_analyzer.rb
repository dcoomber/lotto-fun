require_relative 'test_helper'

class TestRankBalls < Minitest::Test
  def test_unusable_data_returns_no_balls
    [nil, [], 'bad response', [1, 'two']].each do |data|
      assert_equal [], LotteryAnalyzer.rank_balls(data, 6, 1..52)
    end
  end

  def test_most_drawn_balls_rank_first
    data = [
      { 'ball1' => 9, 'ball2' => 7 },
      { 'ball1' => 7, 'ball2' => 3 },
      { 'ball1' => 3, 'ball2' => 7 }
    ]

    assert_equal [7, 3, 9], LotteryAnalyzer.rank_balls(data, 2, [3, 7, 9])
  end

  def test_undrawn_balls_rank_last_with_ties_by_ball_number
    assert_equal [3, 1, 2], LotteryAnalyzer.rank_balls([{ 'ball1' => 3 }], 1, 1..3)
  end

  def test_skips_non_hash_rows_and_missing_balls
    data = [{ 'ball1' => 5 }, 'not a draw', { 'ball1' => nil }]

    assert_equal [5, 4], LotteryAnalyzer.rank_balls(data, 1, 4..5)
  end

  def test_accepts_string_ball_values
    assert_equal [12, 11], LotteryAnalyzer.rank_balls([{ 'ball1' => '12' }], 1, 11..12)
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
end
