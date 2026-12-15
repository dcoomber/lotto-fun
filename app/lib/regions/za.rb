require 'date'
require 'json'
require 'net/http'
require 'uri'
require_relative '../history_error'

module Regions
  # South African National Lottery. The site only serves South African IP addresses.
  module ZA
    HISTORY_URL = URI('https://www.nationallottery.co.za/api/engine/draw/issueWinPoolInfoPageQuery')

    # The current operator took over on 1 June 2026 and changed the ball pools
    # (Lotto 1-58 to 1-52, powerball 1-20 to 1-16). Earlier draws are not comparable.
    HISTORY_START = Date.new(2026, 6, 1)

    # Comfortably more than a year of twice weekly draws.
    PAGE_SIZE = 500

    GAMES = [
      { name: 'Lotto', id: 11101, balls: 6, pool: 1..52 },
      { name: 'Powerball', id: 11201, balls: 5, pool: 1..50, special: 'powerball', special_pool: 1..16 }
    ].freeze

    def self.fetch_history(game)
      response = Net::HTTP.start(HISTORY_URL.host, HISTORY_URL.port, use_ssl: true, open_timeout: 10, read_timeout: 30) do |http|
        http.post(HISTORY_URL.path, JSON.generate(request_body(game)), 'Content-Type' => 'application/json')
      end
      unless response.is_a?(Net::HTTPSuccess)
        raise HistoryError, "HTTP #{response.code} from #{HISTORY_URL.host} (are you on a South African IP address?)"
      end

      parse_history(game, response.body)
    rescue SocketError, SystemCallError, IOError, Timeout::Error, OpenSSL::SSL::SSLError, Net::ProtocolError => e
      raise HistoryError, "could not reach #{HISTORY_URL.host}: #{e.message} (are you on a South African IP address?)"
    end

    # Converts an API response into rows of 'ball1'..'ballN', plus the special ball if the game has one.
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

    # The last number is the bonus ball (Lotto), which is ignored, or the powerball.
    def self.parse_draw(game, row)
      *main, last = Array(row['winNumList']).map { |number| Integer(number.to_s, 10, exception: false) }
      last_pool = game[:special_pool] || game[:pool]

      # Out of range numbers mean that the game's rules have changed, which would skew the predictions.
      unless main.size == game[:balls] && main.all? { |ball| game[:pool].cover?(ball) } && last_pool.cover?(last)
        raise HistoryError, "unexpected numbers in draw #{row['wagerIssue']}: #{row['winNumList']}"
      end

      draw = main.each.with_index(1).to_h { |ball, position| ["ball#{position}", ball] }
      draw[game[:special]] = last if game[:special]
      draw
    end
    private_class_method :parse_draw
  end
end
