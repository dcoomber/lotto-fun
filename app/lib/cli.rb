require_relative 'draw_store'
require_relative 'history_error'
require_relative 'predictor'
require_relative 'regions/uk'
require_relative 'regions/za'

module CLI
  REGIONS = { 'uk' => Regions::UK, 'za' => Regions::ZA }.freeze

  DATA_DIR = File.expand_path('../../data', __dir__)

  USAGE = "Usage: predict.rb REGION\n" \
          "  REGION  one of: #{REGIONS.keys.join(', ')}".freeze

  # Returns the process exit status.
  def self.run(args, out: $stdout, err: $stderr, data_dir: DATA_DIR)
    region_name, *extra = args.map(&:downcase)
    region = REGIONS[region_name]

    if region.nil? || extra.any?
      err.puts "Error: Unknown region '#{region_name}'" if region_name && region.nil?
      err.puts USAGE
      return 2
    end

    # One game failing should not hide the predictions for the others.
    results = region::GAMES.map do |game|
      store = DrawStore.new(File.join(data_dir, region_name, "#{game[:name].downcase.tr(' ', '_')}.csv"), game)
      predict(region, game, store, out, err)
    end
    results.all? ? 0 : 1
  end

  def self.predict(region, game, store, out, err)
    updated = update(region, game, store, err)
    missing = store.missing
    err.puts "Warning: #{game[:name]}: missing draws: #{missing.join(', ')}" if missing.any?
    out.puts '', Predictor.report(game, store.draws)
    updated
  rescue HistoryError => e
    err.puts "Error: #{game[:name]}: #{e.message}"
    false
  end
  private_class_method :predict

  # Saves the latest draws. If that fails, the saved draws have to do. Returns false
  # if the failure needs attention, rather than the site just being unreachable.
  def self.update(region, game, store, err)
    added = store.add(region.fetch_history(game))
    err.puts "#{game[:name]}: saved #{added} new result(s)" if added.positive?
    true
  rescue HistoryError => e
    latest = store.draws.last
    raise unless latest

    unreachable = e.is_a?(UnreachableError)
    err.puts "#{unreachable ? 'Warning' : 'Error'}: #{game[:name]}: #{e.message}"
    err.puts "Warning: #{game[:name]}: using saved draws up to #{latest.date}"
    unreachable
  end
  private_class_method :update
end
