extends Node
class_name RulesManager

# Facade for all rule modules. Exposed as an AutoLoad singleton (RulesSingleton).

func validate_play(
	hand: Array,
	selected_card: CardData,
	led_suit: int,
	trump_suit: int
) -> bool:
	# Convert to a typed Array[CardData] before delegating.
	var typed_hand: Array[CardData] = []
	typed_hand.resize(hand.size())
	for i in range(hand.size()):
		typed_hand[i] = hand[i] as CardData
	return PlayValidator.is_legal_play(typed_hand, selected_card, led_suit, trump_suit)

func play_trick(
	plays_in_order: Array[CardData],
	led_suit: int,
	trump_suit: int
) -> int:
	return CardComparison.trick_winner_index(plays_in_order, led_suit, trump_suit)

func resolve_one_card(
	plays_in_order: Array[CardData],
	trump_suit: int
) -> TrickResult:
	# OneCardRound returns a TrickResult for one-card rounds.
	return OneCardRound.resolve(plays_in_order, trump_suit)

func finalize_scores(
	bids: Array[int],
	tricks_won: Array[int]
) -> ScoringResult:
	return ScoringRules.score_round(bids, tricks_won)
