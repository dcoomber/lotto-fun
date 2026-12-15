require_relative 'history_error'

# The numbers from one draw (or one round of a draw). special is empty for
# games without separately drawn balls.
Draw = Struct.new(:main, :special) do
  # Out of range numbers mean that a game's rules have changed, which would skew the predictions.
  def self.build(game, id, main, special = [])
    draw = new(main, special)
    valid = fits?(main, game[:balls], game[:pool]) && fits?(special, game[:special_balls] || 0, game[:special_pool])
    raise HistoryError, "unexpected numbers in draw #{id}: #{draw.to_a}" unless valid

    draw
  end

  def self.fits?(numbers, count, pool)
    numbers.is_a?(Array) && numbers.size == count && numbers.all? { |number| pool.cover?(number) }
  end
  private_class_method :fits?
end
