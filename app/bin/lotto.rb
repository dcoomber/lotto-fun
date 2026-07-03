require_relative '../lib/rest.rb'
require_relative '../lib/lottery_analyzer.rb'

# Constants
LOTTO_NUM_BALLS = 6
LOTTO_URL = 'https://www.nationallottery.co.za/index.php?task=results.getHistoricalData&Itemid=265&option=com_weaver&controller=lotto-history'
LOTTO_GAME_NAME = 'LOTTO'

# Parse arguments
number_of_draws = (ARGV[0].to_i > 0) ? ARGV[0].to_i : 1

# Fetch historical data
lotto_response_code, lotto_response = history_request(LOTTO_URL, LOTTO_GAME_NAME)

unless lotto_response_code == 200
  warn "Error: Failed to fetch lotto history (HTTP #{lotto_response_code})"
  exit 1
end

unless lotto_response && lotto_response['data']
  warn "Error: Invalid response format from lotto API"
  exit 1
end

# Analyze draws
draw_probability = LotteryAnalyzer.analyze_draws(lotto_response['data'], LOTTO_NUM_BALLS, number_of_draws)

if draw_probability.empty?
  warn "Error: No draw data available for analysis"
  exit 1
end

# Generate predictions
predictions = LotteryAnalyzer.generate_predictions(draw_probability, LOTTO_NUM_BALLS)

puts ''
puts "Lotto predictions for #{number_of_draws} draw(s)"
puts '======================================================'
puts "Most probable:   #{predictions[:most].sort}"
puts "Median probable: #{predictions[:median].sort}"
puts "Least probable:  #{predictions[:least].sort}"
puts "Mix probable:    #{predictions[:mix].sort}"
