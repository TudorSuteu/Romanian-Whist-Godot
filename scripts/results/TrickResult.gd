extends RefCounted
class_name TrickResult

enum Outcome { RESOLVED, REDO }

const NO_WINNER: int = -1

var outcome: int = Outcome.REDO
var winner_index: int = NO_WINNER

# Creates a resolved result with a winner index in trick order.
static func resolved(parameter_winner_index: int) -> TrickResult:
	assert(parameter_winner_index >= 0, "TrickResult.resolved: winner index must be >= 0")
	var result := TrickResult.new()
	result.outcome = Outcome.RESOLVED
	result.winner_index = parameter_winner_index
	return result

# Creates a redo result with no winner.
static func redo() -> TrickResult:
	var result := TrickResult.new()
	result.outcome = Outcome.REDO
	result.winner_index = NO_WINNER
	return result

func is_redo() -> bool:
	return outcome == Outcome.REDO

func is_resolved() -> bool:
	return outcome == Outcome.RESOLVED
