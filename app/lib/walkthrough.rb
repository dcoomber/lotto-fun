require_relative 'predictor'

# Checks what the picks would have won. Before each draw from a date, the picks are
# made from the earlier draws only, as a run would have made them, then compared with
# the draw. A significant win matches all of the balls picked, or all but one.
module Walkthrough
  # With fewer earlier draws, the picks mean little.
  MIN_HISTORY = 10

  # main is how many main balls matched, and special the matching special balls. For
  # games where the special ball isn't picked (e.g. the bonus), it is the bonus if picked.
  Win = Struct.new(:draw, :bucket, :pick, :main, :special, keyword_init: true)

  # rounds is whether the game has draws with several rounds.
  Result = Struct.new(:checked, :skipped, :wins, :rounds, keyword_init: true)

  # draws are a game's saved draws, oldest first, and from is a Date.
  def self.check(game, draws, from:)
    result = Result.new(checked: 0, skipped: 0, wins: [], rounds: draws.any? { |draw| draw.round > 1 })

    draws.select { |draw| draw.date >= from.iso8601 }.each do |draw|
      # The other rounds of the same draw are not earlier.
      history = draws.select { |earlier| earlier.number < draw.number }
      next result.skipped += 1 if history.size < MIN_HISTORY

      result.checked += 1
      Predictor.picks(game, history).each do |bucket, pick|
        win = win(draw, bucket, pick)
        result.wins << win if win
      end
    end
    result
  end

  def self.report(game, result, from:)
    lines = result.wins.map do |win|
      draw = win.draw
      round = " round #{draw.round}" if result.rounds
      matched = [win.main, ("#{game[:special]}: #{win.special.join(', ')}" if win.special.any?)].compact.join(' + ')
      "Draw #{draw.number}#{round} (#{draw.date}) #{Predictor::LABELS[win.bucket].ljust(13)} " \
        "#{Predictor.line(game, win.pick)} matched #{matched}"
    end

    ["#{game[:name]} from #{from.iso8601}", '=' * 54, *lines, summary(result)].join("\n")
  end

  def self.win(draw, bucket, pick)
    main = (pick[:main] & draw.main).size
    special = pick[:special] ? pick[:special] & draw.special : pick[:main] & draw.special
    matched = main + (pick[:special] ? special.size : 0)
    picked = pick[:main].size + pick[:special].to_a.size
    Win.new(draw: draw, bucket: bucket, pick: pick, main: main, special: special) if matched >= picked - 1
  end
  private_class_method :win

  def self.summary(result)
    wins = result.wins.size
    skipped = " (#{result.skipped} skipped with fewer than #{MIN_HISTORY} earlier draws)" if result.skipped.positive?
    "Checked #{count(result.checked, 'draw')}: " \
      "#{wins.zero? ? 'no significant wins' : count(wins, 'significant win')}#{skipped}"
  end
  private_class_method :summary

  def self.count(number, noun)
    "#{number} #{noun}#{'s' unless number == 1}"
  end
  private_class_method :count
end
