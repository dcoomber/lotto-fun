require 'minitest/mock'
require 'stringio'
require_relative 'test_helper'
require_relative '../app/lib/cli'

class TestCLI < Minitest::Test
  def setup
    @out = StringIO.new
    @err = StringIO.new
  end

  def test_predicts_every_game_in_the_region
    assert_equal 0, run_cli(%w[za])
    assert_includes @out.string, 'Lotto predictions'
    assert_includes @out.string, 'Powerball predictions'
    assert_empty @err.string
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

  private

  # Runs the CLI against saved responses instead of the network.
  def run_cli(args, failing: nil)
    fetch = lambda do |game|
      raise HistoryError, 'HTTP 403' if game[:name] == failing

      Regions::ZA.parse_history(game, fixture("za/#{game[:name].downcase}.json"))
    end
    Regions::ZA.stub(:fetch_history, fetch) { CLI.run(args, out: @out, err: @err) }
  end
end
