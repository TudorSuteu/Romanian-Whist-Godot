extends Node
class_name DeckBuilder

@export_dir var art_dir: String = "res://assets/cards"

const SUITS: Array[int] = [
	CardData.Suit.CLUBS,
	CardData.Suit.DIAMONDS,
	CardData.Suit.HEARTS,
	CardData.Suit.SPADES
]

# Ranks 2..14 where 11 = J, 12 = Q, 13 = K, 14 = A.
const RANKS_ASCENDING: Array[int] = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14]

const MIN_PLAYERS: int = 3
const MAX_PLAYERS: int = 6
const CARDS_PER_PLAYER_TARGET: int = 8
const EXTRA_CARDS: int = 2

var rng := RandomNumberGenerator.new()

func build_deck(num_players: int) -> Array[CardData]:
	assert(
		num_players >= MIN_PLAYERS and num_players <= MAX_PLAYERS,
		"Supported players: %d..%d" % [MIN_PLAYERS, MAX_PLAYERS]
	)
	var target_cards := num_players * CARDS_PER_PLAYER_TARGET + EXTRA_CARDS
	
	var art_by_suit_and_rank: Dictionary = CardArt.build_art_map(art_dir)
	var deck: Array[CardData] = build_full_deck(art_by_suit_and_rank)
	trim_deck_to_target(deck, target_cards)
	deck.shuffle()
	return deck
	
func build_full_deck(art_by_suit_and_rank: Dictionary) -> Array[CardData]:
	# Builds a full 52-card deck with optional art lookups.
	var deck: Array[CardData] = []
	for suit_value in SUITS:
		for rank_value in RANKS_ASCENDING:
			var card := CardData.new()
			card.suit = suit_value
			card.rank = rank_value
			if art_by_suit_and_rank.has(suit_value):
				var suit_map := art_by_suit_and_rank[suit_value] as Dictionary
				if suit_map.has(rank_value):
					card.front_texture = suit_map[rank_value]
			deck.append(card)
	return deck

func trim_deck_to_target(deck: Array[CardData], target_cards: int) -> void:
	# Removes cards by rank until the deck reaches the target size.
	rng.randomize()
	
	var rank_index := 0
	while deck.size() > target_cards and rank_index < RANKS_ASCENDING.size():
		var current_rank: int = RANKS_ASCENDING[rank_index]
		
		# Collect indices of all cards with the current rank.
		var indices_for_rank: Array[int] = []
		var index := 0
		while index < deck.size():
			if deck[index].rank == current_rank:
				indices_for_rank.append(index)
			index += 1

		if indices_for_rank.is_empty():
			rank_index += 1
			continue
			
		# Remove one random card of this rank (random suit).
		var choice_index := rng.randi_range(0, indices_for_rank.size() - 1)
		var remove_at := indices_for_rank[choice_index]
		deck.remove_at(remove_at)
		
	# Safety fallback for cases where the target is still not reached.
	while deck.size() > target_cards:
		deck.remove_at(rng.randi_range(0, deck.size() - 1))
