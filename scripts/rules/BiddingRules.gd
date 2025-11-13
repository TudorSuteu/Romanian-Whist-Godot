extends Node
class_name BiddingRules

# Returns whether a bid is allowed given current partial bids and the "no-sum" rule.
static func is_bid_allowed(
	partial_bids: Array[int],
	bidder_index: int,
	proposed_bid: int,
	tricks_in_round: int,
	num_players: int,
	no_sum_rule: bool = true
) -> bool:
	if proposed_bid < 0 or proposed_bid > tricks_in_round:
		return false
		
	if no_sum_rule and bidder_index == num_players - 1:
		var total_bids_before := 0
		for bid_value in partial_bids:
			total_bids_before += bid_value
		if total_bids_before + proposed_bid == tricks_in_round:
			return false
			
	return true

# Returns the single forbidden bid for the last bidder, or -1 if none applies.
static func forbidden_value_for_last_bid(
	partial_bids: Array[int],
	tricks_in_round: int,
	num_players: int,
	no_sum_rule: bool = true
) -> int:
	if not no_sum_rule:
		return -1
	if partial_bids.size() != num_players - 1:
		return -1
		
	var sum_before: int = 0
	for value in partial_bids:
		sum_before += value
		
	var forbidden: int = tricks_in_round - sum_before
	if forbidden < 0 or forbidden > tricks_in_round:
		return -1
	return forbidden
