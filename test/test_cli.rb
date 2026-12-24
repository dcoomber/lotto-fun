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
    assert_equal ['Lotto picks', 'Powerball picks'], @out.string.scan(/.* picks$/)
    refute_match(/Error|Warning/, @err.string)
    refute_match(/ from /, @out.string)
  end

  def test_walks_through_the_draws_from_a_date
    assert_equal 0, run_cli(%w[za 2026-12-01])

    assert_equal ['Lotto from 2026-12-01', 'Lotto picks', 'Powerball from 2026-12-01', 'Powerball picks'],
                 @out.string.scan(/^\w.* (?:from \S+|picks)$/)
    assert_includes @out.string, 'Checked 0 draws: no significant wins (4 skipped with fewer than 10 earlier draws)'
  end

  def test_predicts_every_uk_game
    assert_equal 0, run_cli(%w[uk])
    assert_equal ['Lotto picks', 'EuroMillions picks', 'Powerball picks', 'Set For Life picks',
                  'Thunderball picks'],
                 @out.string.scan(/.* picks$/)
    refute_match(/Error|Warning/, @err.string)
  end

  def test_region_is_case_insensitive
    assert_equal 0, run_cli(%w[ZA])
  end

  def test_rejects_bad_arguments
    [[], %w[fr], %w[za 10], %w[za 2026-13-01], %w[za 20261201], %w[za 2026-W49], %w[za 2026-12-01 x]].each do |args|
      assert_equal 2, run_cli(args), "expected #{args} to be rejected"
    end
    assert_includes @err.string, "Unknown region 'fr'"
    assert_includes @err.string, "Invalid date '2026-13-01'"
    assert_includes @err.string, 'Usage:'
    assert_empty @out.string
  end

  def test_one_failing_game_does_not_stop_the_others
    assert_equal 1, run_cli(%w[za], failing: 'Lotto')
    assert_includes @err.string, 'Error: Lotto: HTTP 403'
    assert_includes @out.string, 'Powerball picks'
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

    online = @out.string.dup
    @out.reopen(+'')

    assert_equal 1, run_cli(%w[za], failing: 'Lotto', with: HistoryError)
    assert_equal online, @out.string
    assert_includes @err.string, 'Error: Lotto: HTTP 403'
    assert_includes @err.string, 'Warning: Lotto: using saved draws up to 2026-12-12'
  end

  def test_damaged_files_are_not_used
    run_cli(%w[za])
    File.write(File.join(@data_dir, 'za', 'lotto.csv'), "nonsense\n")
    @out.reopen(+'')

    assert_equal 1, run_cli(%w[za])
    assert_equal ['Powerball picks'], @out.string.scan(/.* picks$/)
    assert_match(/Error: Lotto: unexpected columns/, @err.string)
  end

  def test_warns_about_missing_draws
    run_cli(%w[za])
    path = File.join(@data_dir, 'za', 'lotto.csv')
    header, oldest, *rest = File.readlines(path)
    old = oldest.sub(/\A\d+/) { |number| (number.to_i - 3).to_s }
    File.write(path, [header, old, oldest, *rest].join)

    assert_equal 0, run_cli(%w[za])
    number = oldest.to_i
    assert_includes @err.string, "Warning: Lotto: missing draws: #{number - 2}, #{number - 1}"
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
