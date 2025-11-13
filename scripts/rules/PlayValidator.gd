extends Node
class_name PlayValidator

# Uses CardComparison.NO_SUIT as the sentinel value for "no led suit".
static func is_legal_play(hand: Array[CardData], selected: CardData, led_suit: int, tromph_suit: int) -> bool:
	if led_suit == CardComparison.NO_SUIT:
		return true

	var has_led := false
	var has_tromph := false
	for card in hand:
		if card.suit == led_suit:
			has_led = true
		if card.suit == tromph_suit:
			has_tromph = true

	# If a card in the led suit exists, it must be followed.
	if has_led:
		return selected.suit == led_suit
	# Otherwise, if trump exists, it must be played.
	if has_tromph:
		return selected.suit == tromph_suit
	# If neither suit exists in hand, any card is legal.
	return true
