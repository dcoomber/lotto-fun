require 'date'
require_relative 'history_error'

# One draw, or one round of a draw for games with several rounds. date is an ISO
# 8601 string, and special holds the separately drawn balls.
Draw = Struct.new(:number, :date, :round, :main, :special) do
  # Out of range numbers mean that a game's rules have changed, which would skew the predictions.
  def self.build(game, number:, date:, main:, special:, round: 1)
    draw = new(number, date, round, main, special)
    unless fits?(main, game[:balls], game[:pool]) && fits?(special, game[:special_balls], game[:special_pool])
      raise HistoryError, "unexpected numbers in draw #{number}: #{[main, special]}"
    end
    raise HistoryError, "unexpected draw number, date or round: #{[number, date, round]}" unless identified?(draw)

    draw
  end

  # Whether both are the same result, whatever order the balls are listed in.
  def matches?(other)
    [self, other].map { |draw| [draw.number, draw.date, draw.round, draw.main.sort, draw.special.sort] }.uniq.one?
  end

  def self.fits?(numbers, count, pool)
    numbers.is_a?(Array) && numbers.size == count && numbers.uniq.size == count && numbers.all? { |number| pool.cover?(number) }
  end
  private_class_method :fits?

  def self.identified?(draw)
    draw.number.is_a?(Integer) && draw.round.is_a?(Integer) && Date.iso8601(draw.date).iso8601 == draw.date
  rescue Date::Error, TypeError
    false
  end
  private_class_method :identified?
end
