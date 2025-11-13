extends Node
class_name OneCardRound

# One-card round resolution:
# 1) Highest trump wins if there is any trump.
# 2) Otherwise highest rank wins.
# 3) If highest rank is tied → redo.
static func resolve(plays_in_order: Array[CardData], trump_suit: int) -> TrickResult:
	var trump_play_indices: Array[int] = []
	for index in range(plays_in_order.size()):
		if plays_in_order[index].suit == trump_suit:
			trump_play_indices.append(index)

	if trump_play_indices.size() > 0:
		var best_trump_index: int = trump_play_indices[0]
		for index in trump_play_indices:
			var current_rank: int = plays_in_order[index].rank
			var best_rank: int = plays_in_order[best_trump_index].rank
			if current_rank > best_rank:
				best_trump_index = index
		return TrickResult.resolved(best_trump_index)

	var highest_rank: int = -1
	var leader_indices: Array[int] = []
	for index in range(plays_in_order.size()):
		var rank_value: int = plays_in_order[index].rank
		if rank_value > highest_rank:
			highest_rank = rank_value
			leader_indices = [index]
		elif rank_value == highest_rank:
			leader_indices.append(index)

	if leader_indices.size() == 1:
		return TrickResult.resolved(leader_indices[0])

	return TrickResult.redo()
