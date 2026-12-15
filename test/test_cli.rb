require 'minitest/mock'
require 'stringio'
require 'tmpdir'
require_relative 'test_helper'
require_relative '../app/lib/cli'

class TestCLI < Minitest::Test
  def setup
    @out = StringIO.new
    @err = StringIO.new
    @data_dir = Dir.mktmpdir
  end

  def teardown
    FileUtils.remove_entry(@data_dir)
  end

  def test_predicts_every_south_african_game
    assert_equal 0, run_cli(%w[za])
    assert_equal ['Lotto predictions', 'Powerball predictions'], @out.string.scan(/.* predictions$/)
    refute_match(/Error|Warning/, @err.string)
  end

  def test_predicts_every_uk_game
    assert_equal 0, run_cli(%w[uk])
    assert_equal ['Lotto predictions', 'EuroMillions predictions', 'Powerball predictions', 'Set For Life predictions',
                  'Thunderball predictions'],
                 @out.string.scan(/.* predictions$/)
    refute_match(/Error|Warning/, @err.string)
  end

  def test_region_is_case_insensitive
    assert_equal 0, run_cli(%w[ZA])
  end

  def test_rejects_bad_arguments
    [[], %w[fr], %w[za 10]].each do |args|
      assert_equal 2, run_cli(args), "expected #{args} to be rejected"
    end
    assert_includes @err.string, "Unknown region 'fr'"
    assert_includes @err.string, 'Usage:'
    assert_empty @out.string
  end

  def test_one_failing_game_does_not_stop_the_others
    assert_equal 1, run_cli(%w[za], failing: 'Lotto')
    assert_includes @err.string, 'Error: Lotto: HTTP 403'
    assert_includes @out.string, 'Powerball predictions'
  end

  def test_saves_new_draws_once
    run_cli(%w[uk])
    assert_includes @err.string, 'Lotto: saved 6 new result(s)'
    assert_equal %w[euromillions.csv lotto.csv powerball.csv set_for_life.csv thunderball.csv], Dir.children(File.join(@data_dir, 'uk')).sort

    @err.truncate(0)
    run_cli(%w[uk])
    refute_includes @err.string, 'saved'
  end

  def test_uses_saved_draws_when_the_site_is_unreachable
    run_cli(%w[za])
    online = @out.string.dup
    @out.reopen(+'')

    assert_equal 0, run_cli(%w[za], failing: 'Lotto')
    assert_equal online, @out.string
    assert_includes @err.string, 'Warning: Lotto: using saved draws up to 2026-12-12'
  end

  def test_other_errors_are_not_hidden_by_saved_draws
    run_cli(%w[za])

    assert_equal 1, run_cli(%w[za], failing: 'Lotto', with: HistoryError)
  end

  private

  # Runs the CLI against saved responses instead of the network.
  def run_cli(args, failing: nil, with: UnreachableError)
    za = lambda do |game|
      raise with, 'HTTP 403' if game[:name] == failing

      Regions::ZA.parse_history(game, fixture("za/#{game[:name].downcase}.json"))
    end
    uk = ->(game) { Regions::UK.parse_history(game, fixture("uk/#{game[:id]}.html")) }

    Regions::ZA.stub(:fetch_history, za) do
      Regions::UK.stub(:fetch_history, uk) { CLI.run(args, out: @out, err: @err, data_dir: @data_dir) }
    end
  end
end
