# Raised when a game's draw history cannot be fetched, understood or saved.
class HistoryError < StandardError; end

# Raised when a lottery site cannot be reached or refuses the request, which may be temporary.
class UnreachableError < HistoryError; end
