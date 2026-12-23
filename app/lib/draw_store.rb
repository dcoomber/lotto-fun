require 'fileutils'
require_relative 'draw'

# Keeps a game's draws in a CSV file, oldest first, so that history outlives
# what the lottery sites show and new draws are added to the end of the file.
class DrawStore
  attr_reader :path

  def initialize(path, game)
    @path = path
    @game = game
  end

  def draws
    return [] unless File.exist?(path)

    header, *rows = File.readlines(path, chomp: true)
    raise HistoryError, "unexpected columns in #{path}" unless header == columns.join(',')

    rows.map { |row| parse(row) }
  end

  # Adds the draws that are not saved yet, and returns how many there were.
  def add(fetched)
    saved = draws.to_h { |draw| [key(draw), draw] }
    changed = fetched.find { |draw| !saved.fetch(key(draw), draw).matches?(draw) }
    raise HistoryError, "draw #{changed.number} on the site does not match #{path}" if changed

    merged = fetched.to_h { |draw| [key(draw), draw] }.merge(saved)
    write(merged.sort.map(&:last)) if merged.size > saved.size
    merged.size - saved.size
  end

  # The numbers of the draws that should be between the saved ones but aren't.
  def missing
    numbers = draws.map(&:number)
    numbers.empty? ? [] : (numbers.min..numbers.max).to_a - numbers
  end

  private

  def key(draw)
    [draw.number, draw.round]
  end

  def columns
    special = @game[:special].tr(' ', '_')
    specials = @game[:special_balls] == 1 ? [special] : (1..@game[:special_balls]).map { |ball| "#{special}#{ball}" }
    ['draw', 'date', 'round', *(1..@game[:balls]).map { |ball| "ball#{ball}" }, *specials]
  end

  # Every value is a number or a date, so there is nothing to quote or escape.
  def parse(row)
    number, date, round, *balls = row.split(',', -1)
    number, round, *balls = [number, round, *balls].map { |value| Integer(value.to_s, 10, exception: false) }
    Draw.build(@game, number: number, date: date, round: round,
                      main: balls.take(@game[:balls]), special: balls.drop(@game[:balls]))
  rescue HistoryError => e
    raise HistoryError, "#{e.message} in #{path}"
  end

  # Replaces the file in one step, so that an interrupted run cannot leave it half written.
  def write(draws)
    FileUtils.mkdir_p(File.dirname(path))
    rows = draws.map { |draw| [draw.number, draw.date, draw.round, *draw.main, *draw.special] }
    File.write("#{path}.tmp", [columns, *rows].map { |row| "#{row.join(',')}\n" }.join)
    File.rename("#{path}.tmp", path)
  end
end
