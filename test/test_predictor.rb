require_relative 'test_helper'
require_relative '../app/lib/draw'
require_relative '../app/lib/predictor'

class TestPredictor < Minitest::Test
  HISTORY = [
    Draw.new(1, '2026-12-01', 1, [7, 3], [4, 1]),
    Draw.new(2, '2026-12-02', 1, [7, 3], [4, 1]),
    Draw.new(3, '2026-12-03', 1, [7, 9], [4, 2])
  ].freeze

  def test_reports_each_bucket
    report = Predictor.report({ name: 'Lotto', balls: 2, pool: [3, 7, 9], special: 'bonus', predict_special: false }, HISTORY)

    assert_equal <<~REPORT.chomp, report
      Lotto picks
      ======================================================
      Most drawn:   [3, 7]
      Median drawn: [3, 7]
      Least drawn:  [3, 9]
      Older mix:    [3, 9]
      Newer mix:    [3, 7]
    REPORT
  end

  def test_picks_main_and_special_balls
    game = { name: 'Powerball', balls: 2, pool: [3, 7, 9], special: 'powerball',
             special_balls: 1, special_pool: 1..5, predict_special: true }
    picks = Predictor.picks(game, HISTORY)

    assert_equal %i[most median least older newer], picks.keys
    assert_equal({ main: [3, 7], special: [4] }, picks[:most])
    assert_equal({ main: [3, 9], special: [5] }, picks[:least])
    assert_nil Predictor.picks(game.merge(predict_special: false), HISTORY)[:most][:special]
  end

  def test_reports_a_single_special_ball
    game = { name: 'Powerball', balls: 2, pool: [3, 7, 9], special: 'powerball',
             special_balls: 1, special_pool: 1..5, predict_special: true }
    report = Predictor.report(game, HISTORY)

    assert_includes report, 'Most drawn:   [3, 7, "powerball: 4"]'
    assert_includes report, 'Median drawn: [3, 7, "powerball: 2"]'
    assert_includes report, 'Least drawn:  [3, 9, "powerball: 5"]'
    assert_match(/^Older mix:    \[\d, \d, "powerball: [1-5]"\]$/, report)
    assert_match(/^Newer mix:    \[\d, \d, "powerball: [1-5]"\]$/, report)
  end

  def test_reports_several_special_balls
    game = { name: 'EuroMillions', balls: 2, pool: [3, 7, 9], special: 'lucky stars',
             special_balls: 2, special_pool: 1..5, predict_special: true }
    report = Predictor.report(game, HISTORY)

    assert_includes report, 'Most drawn:   [3, 7, "lucky stars: 1, 4"]'
    assert_includes report, 'Least drawn:  [3, 9, "lucky stars: 3, 5"]'
    assert_match(/^Older mix:    \[\d, \d, "lucky stars: [1-5], [1-5]"\]$/, report)
    assert_match(/^Newer mix:    \[\d, \d, "lucky stars: [1-5], [1-5]"\]$/, report)
  end
end
