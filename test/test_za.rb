require_relative 'test_helper'
require_relative '../app/lib/regions/za'

class TestZA < Minitest::Test
  LOTTO, POWERBALL = Regions::ZA::GAMES

  def test_parses_lotto_draws_without_the_bonus_ball
    history = Regions::ZA.parse_history(LOTTO, fixture('za/lotto.json'))

    assert_equal 4, history.size
    assert_equal({ 'ball1' => 26, 'ball2' => 52, 'ball3' => 16, 'ball4' => 12, 'ball5' => 15, 'ball6' => 29 }, history.first)
  end

  def test_parses_powerball_draws_with_the_powerball
    history = Regions::ZA.parse_history(POWERBALL, fixture('za/powerball.json'))

    assert_equal 4, history.size
    assert_equal({ 'ball1' => 38, 'ball2' => 25, 'ball3' => 26, 'ball4' => 46, 'ball5' => 49, 'powerball' => 10 }, history.first)
  end

  def test_skips_draws_without_results
    body = response([{ 'winNumList' => [] }, { 'winNumList' => nil }, { 'winNumList' => %w[1 2 3 4 5 6 7] }])

    assert_equal 1, Regions::ZA.parse_history(LOTTO, body).size
  end

  def test_rejects_numbers_outside_the_pool
    assert_history_error(/unexpected numbers in draw 2650/) do
      Regions::ZA.parse_history(LOTTO, response([{ 'wagerIssue' => 2650, 'winNumList' => %w[46 39 56 21 51 35 4] }]))
    end
    assert_history_error(/unexpected numbers/) do
      Regions::ZA.parse_history(POWERBALL, response([{ 'winNumList' => %w[1 2 3 4 5 17] }]))
    end
  end

  def test_rejects_the_wrong_number_of_balls
    assert_history_error(/unexpected numbers/) do
      Regions::ZA.parse_history(LOTTO, response([{ 'winNumList' => %w[1 2 3 4 5 6] }]))
    end
  end

  def test_rejects_non_numeric_balls
    assert_history_error(/unexpected numbers/) do
      Regions::ZA.parse_history(LOTTO, response([{ 'winNumList' => %w[1 2 x 4 5 6 7] }]))
    end
  end

  def test_rejects_incomplete_history
    assert_history_error(/only received 1 of 600 draws/) do
      Regions::ZA.parse_history(LOTTO, response([{ 'winNumList' => %w[1 2 3 4 5 6 7] }], total: 600))
    end
  end

  def test_rejects_unusable_responses
    assert_history_error(/not JSON/) { Regions::ZA.parse_history(LOTTO, '<!DOCTYPE html>') }
    assert_history_error(/unexpected response/) { Regions::ZA.parse_history(LOTTO, '{"code":500,"data":null}') }
    assert_history_error(/unexpected response/) { Regions::ZA.parse_history(LOTTO, '[]') }
    assert_history_error(/no draws found/) { Regions::ZA.parse_history(LOTTO, response([])) }
  end

  private

  def assert_history_error(message, &block)
    assert_match message, assert_raises(HistoryError, &block).message
  end

  def response(rows, total: rows.size)
    JSON.generate('code' => 0, 'data' => { 'total' => total, 'list' => rows })
  end
end
