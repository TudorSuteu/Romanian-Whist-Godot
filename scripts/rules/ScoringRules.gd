extends Node
class_name ScoringRules

const BASE_SCORE: int = 5

# Scores a round according to:
# - If bid == tricks_won: BASE_SCORE + bid.
# - Otherwise: -|bid - tricks_won|.
static func score_round(bids: Array[int], tricks_won: Array[int]) -> ScoringResult:
	_validate_inputs(bids, tricks_won)

	var scores: Array[int] = []
	scores.resize(bids.size())

	var successful_players: Array[int] = []

	for player_index in range(bids.size()):
		var bid: int = bids[player_index]
		var won: int = tricks_won[player_index]

		if bid == won:
			scores[player_index] = BASE_SCORE + bid
			successful_players.append(player_index)
			continue

		var penalty: int = abs(bid - won)
		scores[player_index] = -penalty

	return ScoringResult.create(scores, successful_players, false)

static func _validate_inputs(bids: Array[int], tricks_won: Array[int]) -> void:
	assert(
		bids.size() == tricks_won.size(),
		"ScoringRules: bids and tricks_won must have the same length."
	)
	for i in range(bids.size()):
		assert(bids[i] >= 0, "ScoringRules: bid must be >= 0 at index %d." % i)
		assert(tricks_won[i] >= 0, "ScoringRules: tricks_won must be >= 0 at index %d." % i)
