require_relative 'history_error'
require_relative 'predictor'
require_relative 'regions/uk'
require_relative 'regions/za'

module CLI
  REGIONS = { 'uk' => Regions::UK, 'za' => Regions::ZA }.freeze

  USAGE = "Usage: predict.rb REGION\n" \
          "  REGION  one of: #{REGIONS.keys.join(', ')}".freeze

  # Returns the process exit status.
  def self.run(args, out: $stdout, err: $stderr)
    region_name, *extra = args
    region = REGIONS[region_name.to_s.downcase]

    if region.nil? || extra.any?
      err.puts "Error: Unknown region '#{region_name}'" if region_name && region.nil?
      err.puts USAGE
      return 2
    end

    # One game failing should not hide the predictions for the others.
    results = region::GAMES.map { |game| predict(region, game, out, err) }
    results.all? ? 0 : 1
  end

  def self.predict(region, game, out, err)
    history = region.fetch_history(game)
    out.puts '', Predictor.report(game, history)
    true
  rescue HistoryError => e
    err.puts "Error: #{game[:name]}: #{e.message}"
    false
  end
  private_class_method :predict
end
