require_relative '../lib/rest.rb'
require_relative '../lib/lottery_analyzer.rb'

# Constants
POWERBALL_NUM_BALLS = 5
POWERBALL_URL = 'https://www.nationallottery.co.za/index.php?task=results.getHistoricalData&Itemid=272&option=com_weaver&controller=powerball-history'
POWERBALL_GAME_NAME = 'POWERBALL'

# Parse arguments
number_of_draws = (ARGV[0].to_i > 0) ? ARGV[0].to_i : 1

# Fetch historical data
powerball_response_code, powerball_response = history_request(POWERBALL_URL, POWERBALL_GAME_NAME)

unless powerball_response_code == 200
  warn "Error: Failed to fetch powerball history (HTTP #{powerball_response_code})"
  exit 1
end

unless powerball_response && powerball_response['data']
  warn "Error: Invalid response format from powerball API"
  exit 1
end

# Analyze main balls
draw_probability = LotteryAnalyzer.analyze_draws(powerball_response['data'], POWERBALL_NUM_BALLS, number_of_draws)

if draw_probability.empty?
  warn "Error: No draw data available for analysis"
  exit 1
end

# Analyze powerball separately
powerball_summary = { 'draw_count' => 0, 'ball_summary' => {} }
powerball_response['data'].each do |draw|
  next unless draw.is_a?(Hash)
  
  powerball_value = draw['powerball']
  next if powerball_value.nil?
  
  powerball_summary['draw_count'] += 1
  powerball_summary['ball_summary'][powerball_value] ||= 0
  powerball_summary['ball_summary'][powerball_value] += 1
end

powerball_probability = {}
if powerball_summary['draw_count'] > 0
  hit_rate = 1
  powerball_summary['ball_summary'].each do |ball, draws|
    probability = draws.to_f / powerball_summary['draw_count'].to_f
    powerball_probability[ball.to_i] = Stats.binomial_probability(hit_rate, number_of_draws, probability)
  end
  powerball_probability = powerball_probability.sort_by { |_ball, prob| -prob }.to_h
end

# Generate predictions
predictions = LotteryAnalyzer.generate_predictions(draw_probability, POWERBALL_NUM_BALLS)

# Get powerball predictions
powerball_keys = powerball_probability.keys
most_probable_powerball = powerball_keys.first || 1
median_probable_powerball = powerball_keys[powerball_keys.size / 2] || 1
least_probable_powerball = powerball_keys.last || 1

puts ''
puts "Powerball predictions for #{number_of_draws} draw(s)"
puts '======================================================'
puts "Most probable:   #{predictions[:most].sort.push("powerball: #{most_probable_powerball}")}"
puts "Median probable: #{predictions[:median].sort.push("powerball: #{median_probable_powerball}")}"
puts "Least probable:  #{predictions[:least].sort.push("powerball: #{least_probable_powerball}")}"
puts "Mix probable:    #{predictions[:mix].sort.push("powerball: #{most_probable_powerball}")}"
