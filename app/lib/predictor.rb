require_relative 'lottery_analyzer'

# Formats the predictions for a single game.
#
# Games are hashes with a :name, a :balls count and, for games with a
# separately drawn ball, a :special ball name (e.g. 'powerball').
module Predictor
  LABELS = {
    most: 'Most probable:',
    median: 'Median probable:',
    least: 'Least probable:',
    mix: 'Mix probable:'
  }.freeze

  def self.report(game, history)
    ranked_balls = LotteryAnalyzer.rank_balls(history, game[:balls], game[:pool])
    predictions = LotteryAnalyzer.generate_predictions(ranked_balls, game[:balls])
    special = game[:special] ? special_predictions(history, game) : {}

    lines = LABELS.map do |bucket, label|
      picks = predictions[bucket].sort
      picks.push("#{game[:special]}: #{special[bucket]}") if game[:special]
      "#{label.ljust(16)} #{picks}"
    end

    ["#{game[:name]} predictions", '=' * 54, *lines].join("\n")
  end

  def self.special_predictions(history, game)
    draws = history.map { |draw| { 'ball1' => draw[game[:special]] } }
    balls = LotteryAnalyzer.rank_balls(draws, 1, game[:special_pool])

    { most: balls.first, median: balls[balls.size / 2], least: balls.last, mix: balls.first }
  end
  private_class_method :special_predictions
end
