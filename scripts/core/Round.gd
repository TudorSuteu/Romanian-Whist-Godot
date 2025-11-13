extends Node
class_name Round

@export var player_count: int = 4
@export var cards_per_player: int = 5

signal trick_won(winner_index: int, winning_card: CardData, trick_number: int)
signal round_scored(scoring: ScoringResult)

const DEBUG_GUARDS := true

var player_hands: Array = []                         # Array[Array[CardData]]
var bids_by_players: Array[int] = []
var tricks_won_by_player: Array[int] = []
var current_tricks_cards: Array[CardData] = []
var led_suit_in_trick: int = CardComparison.NO_SUIT
var tromph_suit_for_round: int = CardComparison.NO_SUIT
var starting_player_index: int = 0
var current_player_index: int = 0

func start_round(
	dealt_hands: Array,
	round_tromph_suit: int,
	starting_index: int,
	initial_bids: Array[int]
) -> void:
	# Validate the shape and integrity of the initial deal.
	_require_deal_shape(dealt_hands)
	_validate_deal_on_start(dealt_hands)
	
	player_hands = dealt_hands
	# Derive from deal to keep exported values consistent with the actual deal.
	player_count = player_hands.size()
	cards_per_player = player_hands[0].size()
	
	tromph_suit_for_round = round_tromph_suit
	starting_player_index = starting_index
	current_player_index = starting_index
	bids_by_players = initial_bids
	tricks_won_by_player = []
	current_tricks_cards = []
	led_suit_in_trick = CardComparison.NO_SUIT
	
	_print_repro_header()
	
	for player_index in range(player_count):
		tricks_won_by_player.append(0)

func play_card_from_current_player(selected_card: CardData) -> void:
	var hand_for_player: Array = player_hands[current_player_index]
	var is_allowed: bool = RulesSingleton.validate_play(
		hand_for_player,
		selected_card,
		led_suit_in_trick,
		tromph_suit_for_round
	)

	if not is_allowed:
		push_error("Illegal play by player %d: %s" % [current_player_index, selected_card.short_label()])
		return
		
	hand_for_player.erase(selected_card)
	player_hands[current_player_index] = hand_for_player
	
	if led_suit_in_trick == CardComparison.NO_SUIT:
		led_suit_in_trick = selected_card.suit
		
	current_tricks_cards.append(selected_card)
	
	var trick_complete: bool = current_tricks_cards.size() == player_count
	
	if trick_complete:
		_resolve_trick_and_advance()
	else:
		# Advance to the next player in turn order.
		current_player_index = (current_player_index + 1) % player_count

func _resolve_trick_and_advance() -> void:
	var winner_index_within_trick: int
	
	if cards_per_player == 1:
		# One-card round resolution (with possible REDO).
		var round_result: TrickResult = RulesSingleton.resolve_one_card(
			current_tricks_cards,
			tromph_suit_for_round
		)
		
		if round_result.is_redo():
			# Full round deck is reshuffled and redealt on a tie.
			_reshuffle_round_deck_after_redo()
			_reset_trick_to_leader()
			return
			
		winner_index_within_trick = round_result.winner_index
	else:
		# Multi-card round uses generic trick winner logic.
		winner_index_within_trick = RulesSingleton.play_trick(
			current_tricks_cards,
			led_suit_in_trick,
			tromph_suit_for_round
		)
		
	var absolute_winner_index: int = (starting_player_index + winner_index_within_trick) % player_count
	tricks_won_by_player[absolute_winner_index] += 1
	
	var winning_card: CardData = current_tricks_cards[winner_index_within_trick]
	print("Player %d won trick with %s" % [absolute_winner_index, winning_card.short_label()])
	
	var total_tricks_so_far := 0
	for tricks_for_player in tricks_won_by_player:
		total_tricks_so_far += tricks_for_player
	emit_signal("trick_won", absolute_winner_index, winning_card, total_tricks_so_far)
	
	starting_player_index = absolute_winner_index
	current_player_index = absolute_winner_index
	_clear_trick_state()

func _reshuffle_round_deck_after_redo() -> void:
	# Collects all cards from the round (hands + current trick), shuffles, and redeals.
	var all_cards: Array[CardData] = []
	
	# Collect from hands.
	for player_index in range(player_count):
		var hand_for_player: Array = player_hands[player_index]
		for card in hand_for_player:
			all_cards.append(card)
		player_hands[player_index] = []
	
	# Collect from the trick.
	for card in current_tricks_cards:
		all_cards.append(card)
	
	if all_cards.is_empty():
		return
	
	all_cards.shuffle()
	
	# Full round restart: clear trick counts.
	for player_index in range(tricks_won_by_player.size()):
		tricks_won_by_player[player_index] = 0
	
	# Redeal with the same matrix shape (player_count x cards_per_player).
	var card_index: int = 0
	for player_index in range(player_count):
		var new_hand: Array = []
		var cards_for_player: int = cards_per_player
		var card_count_for_player: int = 0
		while card_count_for_player < cards_for_player and card_index < all_cards.size():
			new_hand.append(all_cards[card_index])
			card_index += 1
			card_count_for_player += 1
		player_hands[player_index] = new_hand

func _restore_trick_to_hands() -> void:
	for index in range(current_tricks_cards.size()):
		var player_index: int = (starting_player_index + index) % player_count
		player_hands[player_index].append(current_tricks_cards[index])

func _reset_trick_to_leader() -> void:
	current_tricks_cards.clear()
	led_suit_in_trick = CardComparison.NO_SUIT
	current_player_index = starting_player_index

func _clear_trick_state() -> void:
	current_tricks_cards.clear()
	led_suit_in_trick = CardComparison.NO_SUIT

func is_round_complete() -> bool:
	for hand_for_player in player_hands:
		if hand_for_player.size() > 0:
			return false
	return true

func finalize_round_scores() -> ScoringResult:
	# Final guard to ensure all cards have been played (catches redo/restore mistakes).
	var total_tricks_played: int = 0
	for tricks_for_player in tricks_won_by_player:
		total_tricks_played += tricks_for_player
	var total_plays_recorded: int = total_tricks_played * player_count + current_tricks_cards.size()
	_require_all_cards_played(player_count, cards_per_player, total_plays_recorded)
	
	var scoring: ScoringResult = RulesSingleton.finalize_scores(bids_by_players, tricks_won_by_player)
	_print_round_summary(scoring)
	
	emit_signal("round_scored", scoring)
	
	return scoring

func _validate_deal_on_start(hands: Array) -> void:
	if not DEBUG_GUARDS:
		return
	_require_non_empty(hands)
	_require_equal_hand_sizes(hands)
	_require_total_cards_matches_matrix(hands)
	_require_unique_cards(hands)

func _require_non_empty(hands: Array) -> void:
	assert(hands.size() >= 2, "Deal: need at least 2 hands.")
	assert(hands[0].size() > 0, "Deal: hands must contain at least 1 card.")

func _require_equal_hand_sizes(hands: Array) -> void:
	var expected: int = hands[0].size()
	for player_index in range(hands.size()):
		assert(
			hands[player_index].size() == expected,
			"Deal: hand %d has %d cards; expected %d." % [player_index, hands[player_index].size(), expected]
		)

func _require_total_cards_matches_matrix(hands: Array) -> void:
	var expected_total: int = hands.size() * hands[0].size()
	var actual_total: int = 0
	for hand in hands:
		actual_total += hand.size()
	assert(actual_total == expected_total, "Deal: total cards %d; expected %d." % [actual_total, expected_total])

func _require_unique_cards(hands: Array) -> void:
	var seen: Dictionary[String, bool] = {}
	for player_index in range(hands.size()):
		for card in hands[player_index]:
			assert(card != null, "Deal: null card found in hand %d." % player_index)
			var key: String = card.id
			assert(not seen.has(key), "Deal: duplicate card id '%s' found (hand %d)." % [key, player_index])
			seen[key] = true

func _require_all_cards_played(
	parameter_player_count: int,
	parameter_cards_per_player: int,
	parameter_total_plays_recorded: int
) -> void:
	if not DEBUG_GUARDS:
		return
	var expected := parameter_player_count * parameter_cards_per_player
	assert(
		parameter_total_plays_recorded == expected,
		"Round: total plays must be %d, got %d." % [expected, parameter_total_plays_recorded]
	)

func _print_repro_header() -> void:
	print(
		"ROUND START | players=", player_count,
		" cards_per_player=", cards_per_player,
		" trump_suit=", tromph_suit_for_round,
		" leader_index=", starting_player_index
	)

func _print_round_summary(scoring: ScoringResult) -> void:
	print(
		"ROUND END   | bids=", bids_by_players,
		" tricks=", tricks_won_by_player,
		" scores=", scoring.score_values,
		" success=", scoring.successful_players
	)

func _require_deal_shape(hands: Array) -> void:
	for player_index in range(hands.size()):
		assert(hands[player_index] is Array, "Deal: hands[%d] must be an Array." % player_index)
		var hand: Array = hands[player_index]
		for card in hand:
			assert(card is CardData, "Deal: hands[%d] contains a non-CardData value." % player_index)
