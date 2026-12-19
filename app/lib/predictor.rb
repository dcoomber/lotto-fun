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
    main = predictions(history.map(&:main), game[:pool], game[:balls])
    special = predictions(history.map(&:special), game[:special_pool], game[:special_balls]) if game[:predict_special]

    lines = LABELS.map do |bucket, label|
      picks = main[bucket].sort
      picks.push("#{game[:special]}: #{special[bucket].sort.join(', ')}") if special
      "#{label.ljust(13)} #{picks}"
    end

    ["#{game[:name]} picks", '=' * 54, *lines].join("\n")
  end

  def self.predictions(draws, pool, num_picks)
    mixes = %i[older newer].to_h { |favour| [favour, WeightedMix.pick(draws, pool, num_picks, favour: favour)] }
    LotteryAnalyzer.generate_predictions(LotteryAnalyzer.rank_balls(draws.flatten, pool), num_picks).merge(mixes)
  end
  private_class_method :predictions
end
