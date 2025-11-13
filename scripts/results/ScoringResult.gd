extends Node
class_name ScoringResult

const NO_PLAYER: int = -1

var score_values: Array[int]
var redo_required: bool
var successful_players: Array[int]

# Allocates and fills a ScoringResult instance for a single round.
static func create(
	parameter_scores_values: Array[int],
	parameter_successful_players: Array[int],
	parameter_redo_required: bool = false
) -> ScoringResult:
	var result := ScoringResult.new()
	result.score_values = parameter_scores_values
	result.successful_players = parameter_successful_players
	result.redo_required = parameter_redo_required
	return result

func is_successful(player_index: int) -> bool:
	return successful_players.has(player_index)

func total_points() -> int:
	var total: int = 0
	for value in score_values:
		total += value
	return total
