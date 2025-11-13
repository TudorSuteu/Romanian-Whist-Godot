extends RefCounted
class_name TestRoundPlay

func run() -> int:
	var RoundScript    = load("res://scripts/core/Round.gd")
	var CardDataScript = load("res://scripts/cards/CardData.gd")

	var failures := 0
	failures += _test_single_trick_then_score(RoundScript, CardDataScript)

	# Drop references so resources can be freed.
	RoundScript = null
	CardDataScript = null
	return failures

func _test_single_trick_then_score(round_script, card_data_script) -> int:
	# Arrange: 4 players, 1 card each (one-card round). Trump = Spades(3).
	var round_node = round_script.new()

	var hands: Array = []
	hands.resize(4)
	for i in range(4):
		hands[i] = []  # Inner arrays left untyped on purpose.

	# Local references avoid indexing into hands that are being mutated during plays.
	var c0 = _mk_card(card_data_script, 2,  9, "P0-H9")   # Hearts 9  (led)
	var c1 = _mk_card(card_data_script, 2, 10, "P1-H10")  # Hearts 10
	var c2 = _mk_card(card_data_script, 1, 12, "P2-DQ")   # Diamonds Q
	var c3 = _mk_card(card_data_script, 3,  8, "P3-S8")   # Spades 8 (trump) -> win

	(hands[0] as Array).append(c0)
	(hands[1] as Array).append(c1)
	(hands[2] as Array).append(c2)
	(hands[3] as Array).append(c3)

	var trump_suit: int = 3
	var starting_index: int = 0
	var bids: Array[int] = _ints([0, 0, 0, 1])  # Only player 3 bids 1.

	round_node.start_round(hands, trump_suit, starting_index, bids)

	# Act: play in order (0..3).
	round_node.play_card_from_current_player(c0)
	round_node.play_card_from_current_player(c1)
	round_node.play_card_from_current_player(c2)
	round_node.play_card_from_current_player(c3)

	# Assert: P3 won the only trick.
	if round_node.tricks_won_by_player[3] != 1:
		print("✘ expected player 3 to win the trick. got: ", round_node.tricks_won_by_player)
		round_node.free()
		return 1

	# End round → score.
	var scoring = round_node.finalize_round_scores()
	var expected_scores := _ints([5, 5, 5, 6])  # BASE(5) + bid.
	if scoring.score_values != expected_scores:
		print("✘ scoring mismatch | got=", scoring.score_values, " expected=", expected_scores)
		round_node.free()
		return 1

	print("✔ single-trick round scored correctly")
	round_node.free()
	return 0

# Helper functions.
func _mk_card(card_data_script, suit: int, rank: int, id_str: String):
	var c = card_data_script.new()
	c.suit = suit
	c.rank = rank
	c.id = id_str
	return c

func _ints(values: Array) -> Array[int]:
	var out: Array[int] = []
	for v in values:
		out.append(int(v))
	return out
