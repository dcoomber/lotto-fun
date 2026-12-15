require_relative 'lottery_analyzer'

# Formats the predictions for a single game.
#
# Games are hashes with a :name, a number of :balls and the :pool they are drawn
# from. :special, :special_balls and :special_pool describe the separately drawn
# balls, which are only predicted if players pick them (:predict_special).
module Predictor
  LABELS = {
    most: 'Most probable:',
    median: 'Median probable:',
    least: 'Least probable:',
    mix: 'Mix probable:'
  }.freeze

  def self.report(game, history)
    main = predictions(history.flat_map(&:main), game[:pool], game[:balls])
    special = predictions(history.flat_map(&:special), game[:special_pool], game[:special_balls]) if game[:predict_special]

    lines = LABELS.map do |bucket, label|
      picks = main[bucket].sort
      picks.push("#{game[:special]}: #{special[bucket].sort.join(', ')}") if special
      "#{label.ljust(16)} #{picks}"
    end

    ["#{game[:name]} predictions", '=' * 54, *lines].join("\n")
  end

  def self.predictions(numbers, pool, num_picks)
    LotteryAnalyzer.generate_predictions(LotteryAnalyzer.rank_balls(numbers, pool), num_picks)
  end
  private_class_method :predictions
end
