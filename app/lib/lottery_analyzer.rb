# Common lottery analysis logic
module LotteryAnalyzer
  # Returns every ball in the pool, most frequently drawn first, ties by ball number.
  def self.rank_balls(data, num_balls, pool)
    draws = Array(data).grep(Hash)
    return [] if draws.empty?

    tally = draws.flat_map { |draw| (1..num_balls).filter_map { |ball| draw["ball#{ball}"]&.to_i } }.tally
    pool.sort_by { |ball| [-tally.fetch(ball, 0), ball] }
  end

  def self.generate_predictions(ranked_balls, num_picks)
    return { most: [], median: [], least: [], mix: [] } if ranked_balls.empty?

    most_probable = ranked_balls.first(num_picks)
    
    median_index = ranked_balls.size / 2
    median_range_start = [median_index - (num_picks / 2), 0].max
    median_range_end = [median_range_start + num_picks - 1, ranked_balls.size - 1].min
    median_probable = ranked_balls[median_range_start..median_range_end] || []
    
    least_probable = ranked_balls.last(num_picks)
    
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
