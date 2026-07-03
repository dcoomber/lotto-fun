# Common lottery analysis logic
require_relative 'stats.rb'

module LotteryAnalyzer
  def self.analyze_draws(data, num_balls, number_of_draws)
    draw_summary = { 'draw_count' => 0, 'ball_summary' => {} }
    
    return {} if data.nil? || !data.is_a?(Array) || data.empty?
    
    data.each do |draw|
      next unless draw.is_a?(Hash)
      
      draw_summary['draw_count'] += 1
      (1..num_balls).each do |ball|
        ball_value = draw["ball#{ball}"]
        next if ball_value.nil?
        
        draw_summary['ball_summary'][ball_value] ||= 0
        draw_summary['ball_summary'][ball_value] += 1
      end
    end
    
    return {} if draw_summary['draw_count'] == 0
    
    # Calculate probabilities
    draw_probability = {}
    hit_rate = 1
    draw_summary['ball_summary'].each do |ball, draws|
      probability = draws.to_f / draw_summary['draw_count'].to_f
      draw_probability[ball.to_i] = Stats.binomial_probability(hit_rate, number_of_draws, probability)
    end
    
    draw_probability.sort_by { |_ball, prob| -prob }.to_h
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
