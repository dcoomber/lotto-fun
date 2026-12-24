require_relative 'lottery_analyzer'
require_relative 'weighted_mix'

# Formats the predictions for a single game.
#
# Games are hashes with a :name, a number of :balls and the :pool they are drawn
# from. :special, :special_balls and :special_pool describe the separately drawn
# balls, which are only predicted if players pick them (:predict_special).
module Predictor
  LABELS = {
    most: 'Most drawn:',
    median: 'Median drawn:',
    least: 'Least drawn:',
    older: 'Older mix:',
    newer: 'Newer mix:'
  }.freeze

  def self.report(game, history)
    lines = picks(game, history).map { |bucket, pick| "#{LABELS[bucket].ljust(13)} #{line(game, pick)}" }

    ["#{game[:name]} picks", '=' * 54, *lines].join("\n")
  end

  # The sorted :main and :special balls picked for each bucket, in the order of LABELS.
  # :special is nil if players don't pick the special balls.
  def self.picks(game, history)
    main = predictions(history.map(&:main), game[:pool], game[:balls])
    special = predictions(history.map(&:special), game[:special_pool], game[:special_balls]) if game[:predict_special]

    LABELS.keys.to_h { |bucket| [bucket, { main: main[bucket].sort, special: special&.fetch(bucket)&.sort }] }
  end

  # One bucket's picks, as they are printed.
  def self.line(game, pick)
    balls = pick[:main].dup
    balls.push("#{game[:special]}: #{pick[:special].join(', ')}") if pick[:special]
    balls.to_s
  end

  def self.predictions(draws, pool, num_picks)
    mixes = %i[older newer].to_h { |favour| [favour, WeightedMix.pick(draws, pool, num_picks, favour: favour)] }
    LotteryAnalyzer.generate_predictions(LotteryAnalyzer.rank_balls(draws.flatten, pool), num_picks).merge(mixes)
  end
  private_class_method :predictions
end
