require_relative 'test_helper'

class TestStats < Minitest::Test
  def test_known_value_single_hit
    # P(X = 1) for n = 10, p = 0.5 is 10 * 0.5 * 0.5**9
    assert_in_delta 0.009765625, Stats.binomial_probability(1, 10, 0.5)
  end

  def test_zero_hits
    # P(X = 0) for n = 5, p = 0.5 is 0.5**5
    assert_in_delta 0.03125, Stats.binomial_probability(0, 5, 0.5)
  end

  def test_certain_outcome
    assert_in_delta 1.0, Stats.binomial_probability(2, 2, 1.0)
  end

  def test_zero_probability
    assert_in_delta 0.0, Stats.binomial_probability(1, 5, 0.0)
  end

  def test_hit_rate_greater_than_draws_returns_zero
    assert_equal 0.0, Stats.binomial_probability(5, 3, 0.5)
  end

  def test_negative_hit_rate_returns_zero
    assert_equal 0.0, Stats.binomial_probability(-1, 5, 0.5)
  end

  def test_probability_below_zero_returns_zero
    assert_equal 0.0, Stats.binomial_probability(1, 5, -0.1)
  end

  def test_probability_above_one_returns_zero
    assert_equal 0.0, Stats.binomial_probability(1, 5, 1.5)
  end
end
