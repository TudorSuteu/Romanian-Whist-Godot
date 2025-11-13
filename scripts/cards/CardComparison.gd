extends Node
class_name CardComparison

const NO_SUIT: int = -1

# Returns true if card_a should win over card_b given led and trump suits.
static func beats(card_a: CardData, card_b: CardData, led_suit: int, tromph_suit: int) -> bool:
	var card_a_is_tromph := card_a.suit == tromph_suit
	var card_b_is_tromph := card_b.suit == tromph_suit
	if card_a_is_tromph != card_b_is_tromph:
		return card_a_is_tromph
	if card_a_is_tromph and card_b_is_tromph:
		return card_a.rank > card_b.rank

	var card_a_is_led := card_a.suit == led_suit
	var card_b_is_led := card_b.suit == led_suit
	if card_a_is_led != card_b_is_led:
		return card_a_is_led

	if card_a.suit == card_b.suit:
		return card_a.rank > card_b.rank

	return false

# Returns the index (in play order) of the winning card in a trick.
static func trick_winner_index(plays_in_order: Array[CardData], led_suit: int, tromph_suit: int) -> int:
	var winner_index := 0
	var current_winner := plays_in_order[0]
	for play_index in range(1, plays_in_order.size()):
		var challenger := plays_in_order[play_index]
		if beats(challenger, current_winner, led_suit, tromph_suit):
			winner_index = play_index
			current_winner = challenger
	return winner_index
