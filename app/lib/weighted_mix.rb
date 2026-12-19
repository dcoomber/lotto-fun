require 'digest'

# Picks balls at random, weighted by when they were commonly drawn.
#
# The draws are split into slices, and each ball scores by how far above average
# it was in each one. Favouring older balls, a score only counts as far as it beats
# the ball's scores in newer slices, i.e. by how much it has cooled off since, and
# the oldest slice counts the most. Favouring newer balls is the same with time reversed.
#
# draws are arrays of ball numbers, oldest draw first.
module WeightedMix
  MAX_SLICES = 4

  # How often a ball is drawn on average in each slice. With fewer, the scores are mostly noise.
  MIN_APPEARANCES = 2

  # The draws and the favour are the seed, so the picks only change when there is a new draw.
  def self.pick(draws, pool, num_picks, favour:)
    seed = Digest::SHA256.hexdigest([favour, *draws].join(',')).hex
    raffle(weights(draws, pool, favour: favour), num_picks, Random.new(seed))
  end

  # As many even slices as the draws allow, oldest first.
  def self.slices(draws, pool)
    return [draws] if draws.empty?

    draws_needed = (MIN_APPEARANCES * pool.size).ceildiv(draws.first.size)
    count = (draws.size / draws_needed).clamp(1, MAX_SLICES)
    Array.new(count) { |i| draws[(i * draws.size / count)...((i + 1) * draws.size / count)] }
  end

  # Every ball weighs at least 1, so that none are ruled out.
  def self.weights(draws, pool, favour:)
    raise ArgumentError, "unknown favour: #{favour}" unless %i[older newer].include?(favour)

    # The most favoured slice comes first.
    slices = slices(draws, pool)
    slices = slices.reverse if favour == :newer
    scores = slices.map { |slice| above_average(slice.flatten, pool) }

    pool.to_h { |ball| [ball, weight(scores.map { |score| score[ball] })] }
  end

  # Draws balls one at a time without putting them back.
  def self.raffle(weights, num_picks, random)
    remaining = weights.dup
    Array.new([num_picks, weights.size].min) do
      ticket = random.rand * remaining.values.sum
      ball = remaining.keys.find { |key| (ticket -= remaining[key]).negative? } || remaining.keys.last
      remaining.delete(ball)
      ball
    end
  end

  def self.above_average(numbers, pool)
    tally = numbers.tally
    average = numbers.size.fdiv(pool.size)
    pool.to_h { |ball| [ball, [tally.fetch(ball, 0) - average, 0.0].max] }
  end
  private_class_method :above_average

  def self.weight(scores)
    1.0 + scores.each_with_index.sum do |score, i|
      best_of_the_rest = scores.drop(i + 1).max || 0.0
      (scores.size - i) * [score - best_of_the_rest, 0.0].max
    end
  end
  private_class_method :weight
end
