require_relative 'history_error'
require_relative 'predictor'
require_relative 'regions/za'

module CLI
  REGIONS = { 'za' => Regions::ZA }.freeze

  USAGE = "Usage: predict.rb REGION [DRAWS]\n" \
          "  REGION  one of: #{REGIONS.keys.join(', ')}\n" \
          "  DRAWS   number of future draws to predict for (default: $DRAWS, or 1)".freeze

  # Returns the process exit status.
  def self.run(args, env: ENV, out: $stdout, err: $stderr)
    region_name, draws_arg, *extra = args
    region = REGIONS[region_name.to_s.downcase]
    draws = parse_draws(draws_arg || env['DRAWS'])

    if region.nil? || draws.nil? || extra.any?
      err.puts "Error: Unknown region '#{region_name}'" if region_name && region.nil?
      err.puts 'Error: DRAWS must be a whole number greater than 0' if draws.nil?
      err.puts USAGE
      return 2
    end

    # One game failing should not hide the predictions for the others.
    results = region::GAMES.map { |game| predict(region, game, draws, out, err) }
    results.all? ? 0 : 1
  end

  def self.parse_draws(value)
    return 1 if value.to_s.empty?

    draws = Integer(value, 10, exception: false)
    draws if draws&.positive?
  end
  private_class_method :parse_draws

  def self.predict(region, game, draws, out, err)
    history = region.fetch_history(game)
    out.puts '', Predictor.report(game, history, draws)
    true
  rescue HistoryError => e
    err.puts "Error: #{game[:name]}: #{e.message}"
    false
  end
  private_class_method :predict
end
