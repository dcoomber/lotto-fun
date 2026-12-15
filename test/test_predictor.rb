require_relative 'test_helper'
require_relative '../app/lib/predictor'

class TestPredictor < Minitest::Test
  HISTORY = [
    { 'ball1' => 7, 'ball2' => 3, 'powerball' => 4 },
    { 'ball1' => 7, 'ball2' => 3, 'powerball' => 4 },
    { 'ball1' => 7, 'ball2' => 9, 'powerball' => 4 },
    { 'ball1' => 7, 'ball2' => 3, 'powerball' => 1 },
    { 'ball1' => 7, 'ball2' => 3, 'powerball' => 1 },
    { 'ball1' => 7, 'ball2' => 3, 'powerball' => 2 }
  ].freeze

  def test_reports_each_bucket
    report = Predictor.report({ name: 'Lotto', balls: 2, pool: [3, 7, 9] }, HISTORY, 1)

    assert_equal <<~REPORT.chomp, report
      Lotto predictions for 1 draw(s)
      ======================================================
      Most probable:   [3, 7]
      Median probable: [3, 7]
      Least probable:  [3, 9]
      Mix probable:    [3, 7]
    REPORT
  end

  def test_reports_the_special_ball_separately
    report = Predictor.report({ name: 'Powerball', balls: 2, pool: [3, 7, 9], special: 'powerball', special_pool: [1, 2, 4] }, HISTORY, 1)

    assert_includes report, 'Most probable:   [3, 7, "powerball: 4"]'
    assert_includes report, 'Median probable: [3, 7, "powerball: 1"]'
    assert_includes report, 'Least probable:  [3, 9, "powerball: 2"]'
    assert_includes report, 'Mix probable:    [3, 7, "powerball: 4"]'
  end

  def test_undrawn_special_ball_is_least_probable
    game = { name: 'Powerball', balls: 2, pool: [3, 7, 9], special: 'powerball', special_pool: 1..4 }

    assert_includes Predictor.report(game, HISTORY, 10), 'Least probable:  [3, 9, "powerball: 3"]'
  end
end
