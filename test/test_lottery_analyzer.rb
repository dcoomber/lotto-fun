require_relative 'test_helper'

class TestAnalyzeDraws < Minitest::Test
  def test_nil_data_returns_empty_hash
    assert_equal({}, LotteryAnalyzer.analyze_draws(nil, 6, 1))
  end

  def test_empty_data_returns_empty_hash
    assert_equal({}, LotteryAnalyzer.analyze_draws([], 6, 1))
  end

  def test_non_array_data_returns_empty_hash
    assert_equal({}, LotteryAnalyzer.analyze_draws('bad response', 6, 1))
  end

  def test_data_without_hashes_returns_empty_hash
    assert_equal({}, LotteryAnalyzer.analyze_draws([1, 'two'], 6, 1))
  end

  def test_probabilities_from_ball_frequency
    # With number_of_draws = 1, P(X = 1) is just the observed frequency,
    # so results are easy to check: 7 in 4/4 draws, 3 in 2/4, 9 in 1/4.
    data = [
      { 'ball1' => 7, 'ball2' => 3 },
      { 'ball1' => 7, 'ball2' => 3 },
      { 'ball1' => 7, 'ball2' => 9 },
      { 'ball1' => 7 }
    ]

    result = LotteryAnalyzer.analyze_draws(data, 2, 1)

    assert_equal [7, 3, 9], result.keys
    assert_in_delta 1.0, result[7]
    assert_in_delta 0.5, result[3]
    assert_in_delta 0.25, result[9]
  end

  def test_skips_non_hash_rows_and_missing_balls
    data = [
      { 'ball1' => 5 },
      'not a draw',
      { 'ball1' => nil }
    ]

    result = LotteryAnalyzer.analyze_draws(data, 1, 1)

    # Two hash rows counted as draws, only one ball value seen
    assert_in_delta 0.5, result[5]
    assert_equal [5], result.keys
  end

  def test_string_ball_values_become_integer_keys
    data = [{ 'ball1' => '12' }]

    result = LotteryAnalyzer.analyze_draws(data, 1, 1)

    assert_equal [12], result.keys
  end
end

class TestGeneratePredictions < Minitest::Test
  def test_empty_input_returns_empty_picks
    expected = { most: [], median: [], least: [], mix: [] }
    assert_equal expected, LotteryAnalyzer.generate_predictions({}, 6)
  end

  def test_picks_from_sorted_probabilities
    # Keys already sorted by descending probability, as analyze_draws returns
    probabilities = (1..10).to_h { |n| [11 - n, 1.0 / n] }

    predictions = LotteryAnalyzer.generate_predictions(probabilities, 6)

    assert_equal [10, 9, 8, 7, 6, 5], predictions[:most]
    assert_equal [8, 7, 6, 5, 4, 3], predictions[:median]
    assert_equal [6, 5, 4, 3, 2, 1], predictions[:least]
    assert_equal [8, 7, 6, 5, 4, 3], predictions[:mix]
  end

  def test_never_picks_more_numbers_than_available
    probabilities = { 3 => 0.3, 2 => 0.2, 1 => 0.1 }

    predictions = LotteryAnalyzer.generate_predictions(probabilities, 5)

    predictions.each_value do |picks|
      assert_operator picks.size, :<=, 3
    end
    assert_equal [3, 2, 1], predictions[:most]
  end

  def test_mix_contains_no_duplicates
    probabilities = (1..10).to_h { |n| [11 - n, 1.0 / n] }

    predictions = LotteryAnalyzer.generate_predictions(probabilities, 6)

    assert_equal predictions[:mix].uniq, predictions[:mix]
  end
end
