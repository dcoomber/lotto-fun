require 'minitest/autorun'
require_relative '../app/lib/lottery_analyzer'

module Fixtures
  def fixture(path)
    File.read(File.join(__dir__, 'fixtures', path))
  end
end

Minitest::Test.include(Fixtures)
