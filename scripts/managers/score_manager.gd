class_name ScoreManager
extends RefCounted
## Handles scoring logic: hand detection and score calculation

enum HandType {
	HIGH_ROLL,
	PAIR,
	TWO_PAIR,
	THREE_OF_A_KIND,
	STRAIGHT,
	FULL_HOUSE,
	FOUR_OF_A_KIND,
	FIVE_OF_A_KIND,
	TESSERA
}

const HAND_BONUSES: Dictionary = {
	HandType.HIGH_ROLL: 0,
	HandType.PAIR: 1,
	HandType.TWO_PAIR: 2,
	HandType.THREE_OF_A_KIND: 3,
	HandType.STRAIGHT: 4,
	HandType.FULL_HOUSE: 5,
	HandType.FOUR_OF_A_KIND: 7,
	HandType.FIVE_OF_A_KIND: 10,
	HandType.TESSERA: 20
}

const HAND_NAMES: Dictionary = {
	HandType.HIGH_ROLL: "High Roll",
	HandType.PAIR: "Pair",
	HandType.TWO_PAIR: "Two Pair",
	HandType.THREE_OF_A_KIND: "Three of a Kind",
	HandType.STRAIGHT: "Straight",
	HandType.FULL_HOUSE: "Full House",
	HandType.FOUR_OF_A_KIND: "Four of a Kind",
	HandType.FIVE_OF_A_KIND: "Five of a Kind",
	HandType.TESSERA: "Tessera"
}


static func calculate_score(dice_values: Array[int], artifact_manager: ArtifactManager = null, wild_count: int = 0) -> Dictionary:
	var result := HandResult.new()

	# Get sum and lowest
	var sum_total: int = 0
	var lowest: int = dice_values[0] if dice_values.size() > 0 else 0

	for value in dice_values:
		sum_total += value
		if value < lowest:
			lowest = value

	result.sum_total = sum_total
	result.lowest_value = lowest

	# Detect hand type (with wild dice support)
	var hand_type := detect_hand_type(dice_values, wild_count)
	result.hand_name = HAND_NAMES[hand_type]
	result.bonus = HAND_BONUSES[hand_type]

	# Apply artifact hand type bonus
	if artifact_manager:
		result.bonus += artifact_manager.get_hand_type_bonus(hand_type)

	# Calculate score: Base = (Sum - Lowest), Mult = (Lowest + Bonus)
	result.base = sum_total - lowest
	result.multiplier = lowest + result.bonus
	result.score = result.base * result.multiplier

	# Apply artifact score multiplier
	if artifact_manager:
		var mult = artifact_manager.get_score_multiplier()
		result.score = int(result.score * mult)

	return result.to_dict()


static func detect_hand_type(dice_values: Array[int], wild_count: int = 0) -> HandType:
	if dice_values.size() == 0:
		return HandType.HIGH_ROLL

	# Count occurrences of each value (excluding wilds from dice_values)
	var counts: Dictionary = {}
	for value in dice_values:
		counts[value] = counts.get(value, 0) + 1

	var count_values: Array = counts.values()
	count_values.sort()
	count_values.reverse()  # Descending order

	# Add wild dice to the highest count
	var best_count: int = count_values[0] + wild_count if count_values.size() > 0 else wild_count
	var total_dice: int = dice_values.size() + wild_count

	# Check for Tessera (7 of a kind)
	if best_count >= 7 and total_dice == 7:
		return HandType.TESSERA

	# Check for 5+ of a kind
	if best_count >= 5:
		return HandType.FIVE_OF_A_KIND

	# Check for Four of a Kind
	if best_count == 4:
		return HandType.FOUR_OF_A_KIND

	# Check for Full House (3 + 2 or 3 + 2 + 2)
	# With wilds, check if we can make a full house
	if best_count >= 3:
		var remaining_wilds = wild_count - (3 - count_values[0]) if count_values[0] < 3 else wild_count
		if remaining_wilds < 0:
			remaining_wilds = 0
		var second_count = count_values[1] + remaining_wilds if count_values.size() >= 2 else remaining_wilds
		if second_count >= 2:
			return HandType.FULL_HOUSE
		return HandType.THREE_OF_A_KIND

	# Check for Straight (5 sequential values)
	# Wilds can fill gaps in straights
	if _has_straight_with_wilds(dice_values, wild_count):
		return HandType.STRAIGHT

	# Check for Two Pair (with wilds potentially helping)
	var pairs = 0
	var remaining_wilds_for_pairs = wild_count
	for c in count_values:
		if c >= 2:
			pairs += 1
		elif c == 1 and remaining_wilds_for_pairs > 0:
			pairs += 1
			remaining_wilds_for_pairs -= 1
	if pairs >= 2:
		return HandType.TWO_PAIR

	# Check for Pair
	if best_count >= 2:
		return HandType.PAIR

	return HandType.HIGH_ROLL


static func _has_straight(dice_values: Array[int]) -> bool:
	# Get unique sorted values
	var unique: Array[int] = []
	for v in dice_values:
		if v not in unique:
			unique.append(v)
	unique.sort()

	if unique.size() < 5:
		return false

	# Check for any 5 consecutive values
	for i in range(unique.size() - 4):
		var is_straight := true
		for j in range(4):
			if unique[i + j + 1] != unique[i + j] + 1:
				is_straight = false
				break
		if is_straight:
			return true

	return false


static func _has_straight_with_wilds(dice_values: Array[int], wild_count: int) -> bool:
	if wild_count == 0:
		return _has_straight(dice_values)

	# Get unique sorted values
	var unique: Array[int] = []
	for v in dice_values:
		if v not in unique:
			unique.append(v)
	unique.sort()

	# Try all possible starting points for a 5-card straight (1-16 for d20)
	for start in range(1, 17):
		var gaps := 0
		for i in range(5):
			var needed := start + i
			if needed not in unique:
				gaps += 1
		if gaps <= wild_count:
			return true

	return false


static func preview_score(dice_values: Array[int], artifact_manager: ArtifactManager = null, wild_count: int = 0) -> String:
	var result := calculate_score(dice_values, artifact_manager, wild_count)
	return "(%d - %d) × %d = %d\n%s" % [
		result["sum"] as int + result["lowest"] as int,  # Show original sum
		result["lowest"],
		result["mult"],
		result["score"],
		result["hand_name"]
	]
