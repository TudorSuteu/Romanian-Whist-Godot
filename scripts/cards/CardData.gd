extends Resource
class_name CardData

@export var id: String = ""  # Unique card identifier, used for deal validation.

# Suits as an enum for easier use in code and the editor.
enum Suit {CLUBS, DIAMONDS, HEARTS, SPADES}
@export_enum("Clubs", "Diamonds", "Hearts", "Spades")
var suit: int = Suit.CLUBS

# Rank from 2 to 14 where 11 = J, 12 = Q, 13 = K, 14 = A.
@export_range(2, 14)
var rank: int = 2

@export var front_texture: Texture2D

func rank_label() -> String:
	if rank >= 2 and rank <= 10:
		return str(rank)
	match rank:
		11: return "J"
		12: return "Q"
		13: return "K"
		14: return "A"
	return "Error rank_label"
		
func suit_label() -> String:
	match suit:
		Suit.CLUBS:    return "♣"
		Suit.DIAMONDS: return "♦"
		Suit.HEARTS:   return "♥"
		Suit.SPADES:   return "♠"
	return "Error suit_label"

func short_label() -> String:
	return "%s%s" % [rank_label(), suit_label()]
