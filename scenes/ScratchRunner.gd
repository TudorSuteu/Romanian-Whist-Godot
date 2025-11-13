extends Node

# adjust paths if needed
const Round_    = preload("res://scripts/core/Round.gd")
const CardData_ = preload("res://scripts/cards/CardData.gd")

func _ready() -> void:
	# Create ONE round instance
	var round_node := Round_.new()
	add_child(round_node)

	# observe signals (portfolio-friendly logging)
	round_node.trick_won.connect(func(idx, card, n): print("SIG trick_won | winner=", idx, " card=", card.short_label(), " trick#", n))
	round_node.round_scored.connect(func(sc): print("SIG round_scored | scores=", sc.score_values, " success=", sc.successful_players))

	var player_count: int = 4
	var cards_per_player: int = 5
	var hands: Array = _fake_deal(player_count, cards_per_player)  # outer untyped, inner arrays hold CardData

	var trump_suit: int = 3
	var starting_index: int = 0
	var bids: Array[int] = _ints([1, 2, 1, 1])   # typed ints (avoids lint noise)

	round_node.start_round(hands, trump_suit, starting_index, bids)

	# If you just want round_scored:
	round_node.tricks_won_by_player = _ints([2, 1, 1, 1])  # sums to cards_per_player (5)
	var scoring: ScoringResult = round_node.finalize_round_scores()
	print("SMOKE | scores=", scoring.score_values, " success=", scoring.successful_players)

	# If you want trick_won as well, comment the 3 lines above and instead play a one-card demo:
	# _play_one_trick_demo(round_node)

# --- helpers ----------------------------------------------------------------

# Return type is just Array (outer untyped). Inner arrays still hold CardData.
func _fake_deal(player_count: int, cards_per_player: int) -> Array:
	var hands: Array = []
	hands.resize(player_count)
	for p in range(player_count):
		hands[p] = []  # inner array

	var uid: int = 0
	for c in range(cards_per_player):
		for p in range(player_count):
			var card = _mk_card((c + p) % 4, 7 + ((c + p) % 8), uid)
			(hands[p] as Array).append(card)
			uid += 1
	return hands

func _mk_card(suit: int, rank: int, uid: int):
	var card = CardData_.new()
	card.suit = suit
	card.rank = rank
	card.id = "C%02d-S%d-R%d" % [uid, suit, rank]
	return card

func _ints(values: Array) -> Array[int]:
	var out: Array[int] = []
	for v in values:
		out.append(int(v))
	return out

func _play_one_trick_demo(round_node) -> void:
	# Build a 1-card deal so a single trick resolves
	var hands: Array = []
	hands.resize(4)
	for i in range(4): hands[i] = []
	var c0 = _mk_card(2,  9, 0)   # Hearts 9
	var c1 = _mk_card(2, 10, 1)   # Hearts 10
	var c2 = _mk_card(1, 12, 2)   # Diamonds Q
	var c3 = _mk_card(3,  8, 3)   # Spades 8 (trump -> winner)
	(hands[0] as Array).append(c0)
	(hands[1] as Array).append(c1)
	(hands[2] as Array).append(c2)
	(hands[3] as Array).append(c3)

	var bids: Array[int] = _ints([0, 0, 0, 1])
	var trump := 3
	round_node.start_round(hands, trump, 0, bids)

	round_node.play_card_from_current_player(c0)
	round_node.play_card_from_current_player(c1)
	round_node.play_card_from_current_player(c2)
	round_node.play_card_from_current_player(c3)

	var scoring: ScoringResult = round_node.finalize_round_scores()
	print("SMOKE | one-card demo | scores=", scoring.score_values)
