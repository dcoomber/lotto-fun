require_relative 'test_helper'
require_relative '../app/lib/draw'
require_relative '../app/lib/walkthrough'

class TestWalkthrough < Minitest::Test
  POWERBALL = { name: 'Powerball', balls: 2, pool: 1..9, special: 'powerball',
                special_balls: 1, special_pool: 1..3, predict_special: true }.freeze
  EUROMILLIONS = { name: 'EuroMillions', balls: 2, pool: 1..9, special: 'lucky stars',
                   special_balls: 2, special_pool: 1..5, predict_special: true }.freeze
  LOTTO = { name: 'Lotto', balls: 3, pool: 1..9, special: 'bonus',
            special_balls: 1, special_pool: 1..9, predict_special: false }.freeze

  def test_checks_the_draws_from_the_date
    result = check(POWERBALL, history(POWERBALL, 12), '2026-12-11')

    assert_equal 2, result.checked
    assert_equal 0, result.skipped
  end

  def test_skips_draws_with_too_little_history
    result = check(POWERBALL, history(POWERBALL, 12), '2026-12-05')

    assert_equal 2, result.checked
    assert_equal 6, result.skipped
  end

  def test_checks_nothing_from_a_later_date
    result = check(POWERBALL, history(POWERBALL, 12), '2027-01-01')

    assert_equal [0, 0, []], [result.checked, result.skipped, result.wins]
  end

  # The most drawn picks are 1, 2 and powerball 3, so they need two of those.
  def test_a_single_special_ball_counts_towards_a_win
    assert_equal [2, [3]], most_drawn_win(POWERBALL, [1, 2], [3])
    assert_equal [1, [3]], most_drawn_win(POWERBALL, [1, 5], [3])
    assert_equal [2, []], most_drawn_win(POWERBALL, [1, 2], [1])
    assert_nil most_drawn_win(POWERBALL, [1, 5], [1])
  end

  # The most drawn picks are 1, 2 and lucky stars 1, 2, so they need three of those.
  def test_every_lucky_star_counts_towards_a_win
    assert_equal [2, [1]], most_drawn_win(EUROMILLIONS, [1, 2], [1, 3])
    assert_equal [1, [1, 2]], most_drawn_win(EUROMILLIONS, [1, 5], [2, 1])
    assert_nil most_drawn_win(EUROMILLIONS, [1, 5], [1, 3])
  end

  # The most drawn picks are 1, 2 and 3, and the bonus isn't picked.
  def test_an_unpicked_bonus_is_only_noted
    assert_equal [2, [3]], most_drawn_win(LOTTO, [1, 2, 9], [3])
    assert_equal [2, []], most_drawn_win(LOTTO, [1, 2, 9], [8])
    assert_nil most_drawn_win(LOTTO, [1, 8, 9], [3])
  end

  def test_the_picks_only_use_earlier_draws
    # Balls 1 to 4 are drawn equally often, so the most drawn are 1 and 2, unless a later
    # draw (or the other round of the same draw) is counted, when they would be 3 and 4.
    game = LOTTO.merge(balls: 2)
    draws = Array.new(10) { |i| Draw.new(i + 1, date(i + 1), 1, i.even? ? [1, 2] : [3, 4], [9]) }
    draws += [1, 2].map { |round| Draw.new(11, date(11), round, [3, 4], [9]) }
    draws << Draw.new(12, date(12), 1, [3, 4], [9])
    result = check(game, draws, date(11))

    assert_equal 3, result.checked
    assert_equal [[12, 1, [3, 4]]], (result.wins.select { |win| win.bucket == :most }.map do |win|
      [win.draw.number, win.draw.round, win.pick[:main]]
    end)
  end

  def test_reports_the_wins_and_a_summary
    wins = [
      Walkthrough::Win.new(draw: Draw.new(11, '2026-12-11', 1, [1, 2], [3]), bucket: :most,
                           pick: { main: [1, 2], special: [3] }, main: 2, special: [3]),
      Walkthrough::Win.new(draw: Draw.new(12, '2026-12-12', 1, [1, 5], [3]), bucket: :newer,
                           pick: { main: [1, 4], special: [3] }, main: 1, special: [3])
    ]
    result = Walkthrough::Result.new(checked: 2, skipped: 3, wins: wins, rounds: false)

    assert_equal <<~REPORT.chomp, Walkthrough.report(POWERBALL, result, from: Date.new(2026, 12, 5))
      Powerball from 2026-12-05
      ======================================================
      Draw 11 (2026-12-11) Most drawn:   [1, 2, "powerball: 3"] matched 2 + powerball: 3
      Draw 12 (2026-12-12) Newer mix:    [1, 4, "powerball: 3"] matched 1 + powerball: 3
      Checked 2 draws: 2 significant wins (3 skipped with fewer than 10 earlier draws)
    REPORT
  end

  def test_reports_rounds_and_bonus_balls
    win = Walkthrough::Win.new(draw: Draw.new(11, '2026-12-11', 2, [1, 2, 9], [3]), bucket: :least,
                               pick: { main: [1, 2, 3], special: nil }, main: 2, special: [3])
    result = Walkthrough::Result.new(checked: 1, skipped: 0, wins: [win], rounds: true)

    assert_equal <<~REPORT.chomp, Walkthrough.report(LOTTO, result, from: Date.new(2026, 12, 11))
      Lotto from 2026-12-11
      ======================================================
      Draw 11 round 2 (2026-12-11) Least drawn:  [1, 2, 3] matched 2 + bonus: 3
      Checked 1 draw: 1 significant win
    REPORT
  end

  def test_says_when_there_are_no_wins
    result = Walkthrough::Result.new(checked: 0, skipped: 0, wins: [], rounds: false)

    assert_equal <<~REPORT.chomp, Walkthrough.report(LOTTO, result, from: Date.new(2027, 1, 1))
      Lotto from 2027-01-01
      ======================================================
      Checked 0 draws: no significant wins
    REPORT
  end

  private

  def check(game, draws, from)
    Walkthrough.check(game, draws, from: Date.iso8601(from))
  end

  def date(day)
    Date.new(2026, 12, day).iso8601
  end

  # The special balls drawn every time in the history, as the comments above say.
  SPECIAL = { 'Powerball' => [3], 'EuroMillions' => [1, 2], 'Lotto' => [4] }.freeze

  # Draws of the first balls in the pool, a day apart from 1 December 2026.
  def history(game, count)
    Array.new(count) { |i| Draw.new(i + 1, date(i + 1), 1, game[:pool].first(game[:balls]), SPECIAL[game[:name]]) }
  end

  # What the most drawn picks matched in a draw after the history, if that was a win.
  def most_drawn_win(game, main, special)
    draws = history(game, 10) << Draw.new(11, date(11), 1, main, special)
    win = check(game, draws, date(11)).wins.find { |found| found.bucket == :most }
    [win.main, win.special] if win
  end
end
