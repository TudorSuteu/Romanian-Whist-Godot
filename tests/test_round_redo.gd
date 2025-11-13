extends RefCounted
class_name TestRoundRedo

const NO_SUIT: int = -1

func run() -> int:
	var RoundScript    = load("res://scripts/core/Round.gd")
	var CardDataScript = load("res://scripts/cards/CardData.gd")

	var failures := 0
	failures += _test_one_card_tie_triggers_redo_and_reshuffle(RoundScript, CardDataScript)

	RoundScript = null
	CardDataScript = null
	return failures

func _test_one_card_tie_triggers_redo_and_reshuffle(round_script, card_data_script) -> int:
	# Arrange: 4 players, 1 card each, trump Spades(3) but all cards are Hearts → no trump; tie on rank 10.
	# In a one-card round, a tie should trigger a REDO that reshuffles the full round deck
	# and restores each player to having exactly 1 card, with the same leader.
	var round_node = round_script.new()

	var hands: Array = []
	hands.resize(4)
	for player_index in range(4):
		hands[player_index] = []

	var trump_suit: int = 3
	var c0 = _mk(card_data_script, 2, 10, "P0-H10")
	var c1 = _mk(card_data_script, 2, 10, "P1-H10")
	var c2 = _mk(card_data_script, 2,  8, "P2-H8")
	var c3 = _mk(card_data_script, 2,  7, "P3-H7")

	(hands[0] as Array).append(c0)
	(hands[1] as Array).append(c1)
	(hands[2] as Array).append(c2)
	(hands[3] as Array).append(c3)

	var bids: Array[int] = _ints([0, 0, 0, 0])

	round_node.start_round(hands, trump_suit, 0, bids)

	# Act: play the trick; tie should trigger REDO + reshuffle.
	round_node.play_card_from_current_player(c0)
	round_node.play_card_from_current_player(c1)
	round_node.play_card_from_current_player(c2)
	round_node.play_card_from_current_player(c3)

	# Assert: no tricks awarded, each player has 1 card again, trick cleared, leader reset.
	if round_node.tricks_won_by_player != _ints([0, 0, 0, 0]):
		print("✘ redo: tricks_won_by_player changed: ", round_node.tricks_won_by_player)
		round_node.free()
		return 1

	for player_index in range(4):
		var hand_for_player: Array = round_node.player_hands[player_index]
		if hand_for_player.size() != 1:
			print("✘ redo: hand size for player ", player_index, " is ", hand_for_player.size(), " (expected 1)")
			round_node.free()
			return 1

	if round_node.current_tricks_cards.size() != 0:
		print("✘ redo: current_tricks_cards not cleared: ", round_node.current_tricks_cards)
		round_node.free()
		return 1

	if round_node.led_suit_in_trick != NO_SUIT:
		print("✘ redo: led_suit_in_trick not reset to NO_SUIT: ", round_node.led_suit_in_trick)
		round_node.free()
		return 1

	if round_node.current_player_index != round_node.starting_player_index:
		print("✘ redo: current_player_index not reset to leader: ", round_node.current_player_index)
		round_node.free()
		return 1

	print("✔ one-card tie triggers full-deck reshuffle & restores round state")
	round_node.free()
	return 0

# helpers
func _mk(card_data_script, suit: int, rank: int, id_str: String):
	var card = card_data_script.new()
	card.suit = suit
	card.rank = rank
	card.id = id_str
	return card

func _ints(values: Array) -> Array[int]:
	var output_values: Array[int] = []
	for value in values:
		output_values.append(int(value))
	return output_values
