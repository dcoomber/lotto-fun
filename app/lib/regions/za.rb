require 'date'
require 'json'
require_relative '../draw'
require_relative '../http'

module Regions
  # South African National Lottery. The site refuses IP addresses outside South Africa.
  module ZA
    HISTORY_URL = URI('https://www.nationallottery.co.za/api/engine/draw/issueWinPoolInfoPageQuery')

    # The current operator took over on 1 June 2026 and changed the ball pools
    # (Lotto 1-58 to 1-52, powerball 1-20 to 1-16). Earlier draws are not comparable.
    HISTORY_START = Date.new(2026, 6, 1)

    # Comfortably more than a year of twice weekly draws.
    PAGE_SIZE = 500

    GAMES = [
      { name: 'Lotto', id: 11101, balls: 6, pool: 1..52,
        special: 'bonus', special_balls: 1, special_pool: 1..52, predict_special: false },
      { name: 'Powerball', id: 11201, balls: 5, pool: 1..50,
        special: 'powerball', special_balls: 1, special_pool: 1..16, predict_special: true }
    ].freeze

    def self.fetch_history(game)
      request = Net::HTTP::Post.new(HISTORY_URL, 'Content-Type' => 'application/json')
      request.body = JSON.generate(request_body(game))
      parse_history(game, HTTP.fetch(request, hint: 'are you on a South African IP address?'))
    end

    def self.parse_history(game, body)
      payload = JSON.parse(body)
      data = payload['data'] if payload.is_a?(Hash) && payload['code'] == 0
      rows = data['list'] if data.is_a?(Hash)
      raise HistoryError, 'unexpected response format' unless rows.is_a?(Array) && rows.all?(Hash)
      raise HistoryError, "only received #{rows.size} of #{data['total']} draws" if rows.size != data['total']

      # Draws without winning numbers have not been drawn yet.
      drawn = rows.reject { |row| Array(row['winNumList']).empty? }
      raise HistoryError, 'no draws found' if drawn.empty?

      drawn.map { |row| parse_draw(game, row) }
    rescue JSON::ParserError
      raise HistoryError, 'response was not JSON'
    end

    def self.request_body(game)
      {
        gameId: game[:id],
        winPoolId: 100, # The main draw, as opposed to Lotto Plus, Powerball Xtra, etc.
        plusFlag: 0,
        startDate: "#{HISTORY_START}T00:00:00Z",
        endDate: "#{Date.today}T23:59:59Z",
        pageNum: 1,
        pageSize: PAGE_SIZE,
        platform: 4
      }
    end
    private_class_method :request_body

    # The last number is the powerball or bonus ball.
    def self.parse_draw(game, row)
      *main, last = Array(row['winNumList']).map { |number| Integer(number.to_s, 10, exception: false) }
      Draw.build(game, number: row['wagerIssue'], date: row['drawTime'].to_s[0, 10], main: main, special: [last])
    end
    private_class_method :parse_draw
  end
end
