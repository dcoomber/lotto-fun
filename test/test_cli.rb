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
    assert_equal 0, run_cli(%w[za 5])
    assert_includes @out.string, 'Lotto predictions for 5 draw(s)'
    assert_includes @out.string, 'Powerball predictions for 5 draw(s)'
    assert_empty @err.string
  end

  def test_draws_come_from_the_environment_unless_given
    run_cli(%w[za], env: { 'DRAWS' => '10' })
    assert_includes @out.string, 'for 10 draw(s)'

    run_cli(%w[za 3], env: { 'DRAWS' => '10' })
    assert_includes @out.string, 'for 3 draw(s)'
  end

  def test_draws_default_to_one
    run_cli(%w[ZA], env: { 'DRAWS' => '' })
    assert_includes @out.string, 'for 1 draw(s)'
  end

  def test_rejects_bad_arguments
    [[], %w[fr], %w[za 0], %w[za ten], %w[za 1 2]].each do |args|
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
  def run_cli(args, env: {}, failing: nil)
    fetch = lambda do |game|
      raise HistoryError, 'HTTP 403' if game[:name] == failing

      Regions::ZA.parse_history(game, fixture("za/#{game[:name].downcase}.json"))
    end
    Regions::ZA.stub(:fetch_history, fetch) { CLI.run(args, env: env, out: @out, err: @err) }
  end
end
