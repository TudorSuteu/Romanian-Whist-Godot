extends Node
class_name CardArt
# Requires CardData.gd with: class_name CardData and enum Suit { CLUBS, DIAMONDS, HEARTS, SPADES }

static func build_art_map(base_dir: String) -> Dictionary:
	# Returns a nested map: { suit_int: { rank_int: Texture2D } }.
	var art_by_suit_and_rank: Dictionary = {}

	var directory := DirAccess.open(base_dir)
	if directory == null:
		push_error("CardArt: Cannot open directory: %s" % base_dir)
		return art_by_suit_and_rank

	directory.list_dir_begin()
	while true:
		var file_name := directory.get_next()
		if file_name == "":
			break
		if directory.current_is_dir():
			continue

		var extension := file_name.get_extension().to_lower()
		if extension not in ["png", "webp", "jpg", "jpeg"]:
			continue

		var base_name := file_name.get_basename().to_lower()  # e.g., "spades_a"
		var tokens := base_name.split("_")
		if tokens.size() != 2:
			push_warning("CardArt: Bad filename (expect 'suit_rank'): %s" % file_name)
			continue

		var suit_token := tokens[0]
		var rank_token := tokens[1]

		var suit_result := try_parse_suit(suit_token)
		if not suit_result["ok"]:
			push_warning("CardArt: Unknown suit '%s' in '%s' (expected clubs/diamonds/hearts/spades)" % [suit_token, file_name])
			continue

		var rank_result := try_parse_rank(rank_token)
		if not rank_result["ok"]:
			push_warning("CardArt: Unknown rank '%s' in '%s' (expected 2..10/j/q/k/a)" % [rank_token, file_name])
			continue

		var suit_value: int = suit_result["value"]
		var rank_value: int = rank_result["value"]

		var texture := load(base_dir.path_join(file_name)) as Texture2D
		if texture == null:
			push_warning("CardArt: Failed to load %s" % file_name)
			continue

		if not art_by_suit_and_rank.has(suit_value):
			art_by_suit_and_rank[suit_value] = {}
		art_by_suit_and_rank[suit_value][rank_value] = texture

	directory.list_dir_end()
	return art_by_suit_and_rank

# Helpers that parse suit and rank tokens into numeric values used by CardData.

static func try_parse_suit(token: String) -> Dictionary:
	var normalized := token.strip_edges().to_lower()
	var result := {"ok": true, "value": 0}
	match normalized:
		"clubs":    result["value"] = CardData.Suit.CLUBS
		"diamonds": result["value"] = CardData.Suit.DIAMONDS
		"hearts":   result["value"] = CardData.Suit.HEARTS
		"spades":   result["value"] = CardData.Suit.SPADES
		_:
			result["ok"] = false
	return result

static func try_parse_rank(token: String) -> Dictionary:
	var normalized := token.strip_edges().to_lower()
	var result := {"ok": true, "value": 0}
	match normalized:
		"j": result["value"] = 11
		"q": result["value"] = 12
		"k": result["value"] = 13
		"a": result["value"] = 14
		_:
			if normalized.is_valid_int():
				var numeric_rank := int(normalized)
				if numeric_rank >= 2 and numeric_rank <= 10:
					result["value"] = numeric_rank
				else:
					result["ok"] = false
			else:
				result["ok"] = false
	return result
