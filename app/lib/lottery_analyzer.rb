# Common lottery analysis logic
require_relative 'stats.rb'

module LotteryAnalyzer
  # Returns each ball in the pool => the probability of it being drawn at least
  # once in the next number_of_draws draws, most frequently drawn first.
  def self.analyze_draws(data, num_balls, pool, number_of_draws)
    draws = Array(data).grep(Hash)
    return {} if draws.empty?

    tally = draws.flat_map { |draw| (1..num_balls).filter_map { |ball| draw["ball#{ball}"]&.to_i } }.tally

    # Rank by frequency rather than probability, which rounds to 1.0 for large numbers of draws.
    pool.sort_by { |ball| [-tally.fetch(ball, 0), ball] }.to_h do |ball|
      frequency = tally.fetch(ball, 0).to_f / draws.size
      [ball, 1 - Stats.binomial_probability(0, number_of_draws, frequency)]
    end
  end

  def self.generate_predictions(draw_probability, num_picks)
    return { most: [], median: [], least: [], mix: [] } if draw_probability.empty?
    
    sorted_keys = draw_probability.keys
    most_probable = sorted_keys.first(num_picks)
    
    median_index = sorted_keys.size / 2
    median_range_start = [median_index - (num_picks / 2), 0].max
    median_range_end = [median_range_start + num_picks - 1, sorted_keys.size - 1].min
    median_probable = sorted_keys[median_range_start..median_range_end] || []
    
    least_probable = sorted_keys.last(num_picks)
    
    # Safe array slicing for mix
    most_slice = most_probable.length >= 4 ? most_probable[2..3] : most_probable.last(2)
    median_slice = median_probable.length >= 4 ? median_probable[2..3] : median_probable.last(2)
    least_slice = least_probable.length >= 4 ? least_probable[2..3] : least_probable.last(2)
    
    mix_probable = (most_slice + median_slice + least_slice).uniq.first(num_picks)
    
    {
      most: most_probable,
      median: median_probable,
      least: least_probable,
      mix: mix_probable
    }
  end
end
