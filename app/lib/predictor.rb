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

  def self.report(game, history, number_of_draws)
    probability = LotteryAnalyzer.analyze_draws(history, game[:balls], game[:pool], number_of_draws)
    predictions = LotteryAnalyzer.generate_predictions(probability, game[:balls])
    special = game[:special] ? special_predictions(history, game, number_of_draws) : {}

    lines = LABELS.map do |bucket, label|
      picks = predictions[bucket].sort
      picks.push("#{game[:special]}: #{special[bucket]}") if game[:special]
      "#{label.ljust(16)} #{picks}"
    end

    ["#{game[:name]} predictions for #{number_of_draws} draw(s)", '=' * 54, *lines].join("\n")
  end

  def self.special_predictions(history, game, number_of_draws)
    draws = history.map { |draw| { 'ball1' => draw[game[:special]] } }
    balls = LotteryAnalyzer.analyze_draws(draws, 1, game[:special_pool], number_of_draws).keys

    { most: balls.first, median: balls[balls.size / 2], least: balls.last, mix: balls.first }
  end
  private_class_method :special_predictions
end
