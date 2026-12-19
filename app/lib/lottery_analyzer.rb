# Common lottery analysis logic
module LotteryAnalyzer
  # Returns every ball in the pool, most frequently drawn first, ties by ball number.
  def self.rank_balls(numbers, pool)
    tally = numbers.tally
    pool.sort_by { |ball| [-tally.fetch(ball, 0), ball] }
  end

  def self.generate_predictions(ranked_balls, num_picks)
    return { most: [], median: [], least: [], mix: [] } if ranked_balls.empty?

    most_drawn = ranked_balls.first(num_picks)
    
    median_index = ranked_balls.size / 2
    median_range_start = [median_index - (num_picks / 2), 0].max
    median_range_end = [median_range_start + num_picks - 1, ranked_balls.size - 1].min
    median_drawn = ranked_balls[median_range_start..median_range_end] || []
    
    least_drawn = ranked_balls.last(num_picks)
    
    # Safe array slicing for mix
    most_slice = most_drawn.length >= 4 ? most_drawn[2..3] : most_drawn.last(2)
    median_slice = median_drawn.length >= 4 ? median_drawn[2..3] : median_drawn.last(2)
    least_slice = least_drawn.length >= 4 ? least_drawn[2..3] : least_drawn.last(2)
    
    mix = if num_picks < 3
            # Too few picks to cover all three, e.g. a powerball. Start with the least
            # drawn, as a mix of five main numbers has one fewer of those.
            [least_drawn.last, most_drawn.first].uniq.first(num_picks)
          else
            (most_slice + median_slice + least_slice).uniq.first(num_picks)
          end
    
    {
      most: most_drawn,
      median: median_drawn,
      least: least_drawn,
      mix: mix
    }
  end
end
