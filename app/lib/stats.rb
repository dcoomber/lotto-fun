module Stats
  def self.binomial_probability(hit_rate, number_of_draws, probability)
    return 0.0 if number_of_draws < hit_rate || hit_rate < 0 || probability < 0 || probability > 1

    factorial_n = (1..number_of_draws).reduce(1, :*)
    factorial_k = (1..hit_rate).reduce(1, :*)
    factorial_n_k = (1..(number_of_draws - hit_rate)).reduce(1, :*)
    binomial_coefficient = factorial_n / (factorial_k * factorial_n_k)
    binomial_coefficient * (probability**hit_rate) * ((1 - probability)**(number_of_draws - hit_rate))
  end
end
