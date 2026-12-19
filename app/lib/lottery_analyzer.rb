# Common lottery analysis logic
module LotteryAnalyzer
  # Returns every ball in the pool, most frequently drawn first, ties by ball number.
  def self.rank_balls(numbers, pool)
    tally = numbers.tally
    pool.sort_by { |ball| [-tally.fetch(ball, 0), ball] }
  end

  def self.generate_predictions(ranked_balls, num_picks)
    return { most: [], median: [], least: [] } if ranked_balls.empty?

    most_drawn = ranked_balls.first(num_picks)

    median_index = ranked_balls.size / 2
    median_range_start = [median_index - (num_picks / 2), 0].max
    median_range_end = [median_range_start + num_picks - 1, ranked_balls.size - 1].min
    median_drawn = ranked_balls[median_range_start..median_range_end] || []

    least_drawn = ranked_balls.last(num_picks)

    {
      most: most_drawn,
      median: median_drawn,
      least: least_drawn
    }
  end
end
