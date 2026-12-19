require 'json'
require_relative '../draw'
require_relative '../http'

module Regions
  # UK National Lottery. The results pages cover the previous 180 days.
  module UK
    HISTORY_URL = 'https://www.national-lottery.co.uk/results/%s/draw-history'.freeze

    GAMES = [
      { name: 'Lotto', id: 'lotto', balls: 6, pool: 1..59,
        special: 'bonus', special_balls: 1, special_pool: 1..59, predict_special: false },
      { name: 'EuroMillions', id: 'euromillions', balls: 5, pool: 1..50,
        special: 'lucky stars', special_balls: 2, special_pool: 1..12, predict_special: true },
      { name: 'Powerball', id: 'powerball', balls: 5, pool: 1..69,
        special: 'powerball', special_balls: 1, special_pool: 1..26, predict_special: true },
      { name: 'Set For Life', id: 'set-for-life', balls: 5, pool: 1..47,
        special: 'life ball', special_balls: 1, special_pool: 1..10, predict_special: true },
      { name: 'Thunderball', id: 'thunderball', balls: 5, pool: 1..39,
        special: 'thunderball', special_balls: 1, special_pool: 1..14, predict_special: true }
    ].freeze

    # The page's data is a stream of JSON strings, pushed by a series of script tags.
    PAGE_DATA = /self\.__next_f\.push\(\[1,("(?:[^"\\]|\\.)*+")\]\)/m

    # A whole JSON array, including any nested arrays and strings.
    DRAW_RESULTS = /"drawResults":(?<array>\[(?:[^\[\]"]++|"(?:[^"\\]|\\.)*+"|\g<array>)*+\])/m

    def self.fetch_history(game)
      parse_history(game, HTTP.fetch(Net::HTTP::Get.new(URI(format(HISTORY_URL, game[:id])))))
    end

    def self.parse_history(game, html)
      data = html.scan(PAGE_DATA).map { |(string)| JSON.parse(string) }.join
      results = data[DRAW_RESULTS, :array]
      raise HistoryError, 'draw results not found in the page' unless results

      history = JSON.parse(results).flat_map { |result| parse_draw(game, result) }
      raise HistoryError, 'no draws found' if history.empty?

      history
    rescue JSON::ParserError
      raise HistoryError, 'unexpected page format'
    end

    # Each Lotto draw has two rounds, the second being the "additional" numbers. Both count.
    def self.parse_draw(game, result)
      raise HistoryError, 'unexpected draw format' unless result.is_a?(Hash)

      numbers = result['drawnNumbers'] || {}
      rounds = numbers.values_at('drawnNumbers', 'drawnNumbersAdditional').compact if numbers.is_a?(Hash)
      raise HistoryError, 'unexpected draw format' unless rounds&.all?(Hash)

      rounds.map.with_index(1) do |balls, round|
        Draw.build(game, number: result['drawNo'], date: result['drawDate'].to_s[0, 10], round: round,
                         main: balls['primaryNumbers'], special: balls['secondaryNumbers'])
      end
    end
    private_class_method :parse_draw
  end
end
