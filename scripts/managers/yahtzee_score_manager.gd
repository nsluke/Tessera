class_name YahtzeeScoreManager
extends RefCounted
## Static scoring calculations for Yahtzee mode


static func calculate_potential_scores(dice_values: Array) -> Dictionary:
	## Returns all 13 potential scores for the given dice
	var scores: Dictionary = {}

	# Count dice values
	var counts: Dictionary = _count_values(dice_values)
	var total_sum: int = _sum_values(dice_values)

	# Upper section
	scores[YahtzeeScorecard.Category.ONES] = _score_upper(dice_values, 1)
	scores[YahtzeeScorecard.Category.TWOS] = _score_upper(dice_values, 2)
	scores[YahtzeeScorecard.Category.THREES] = _score_upper(dice_values, 3)
	scores[YahtzeeScorecard.Category.FOURS] = _score_upper(dice_values, 4)
	scores[YahtzeeScorecard.Category.FIVES] = _score_upper(dice_values, 5)
	scores[YahtzeeScorecard.Category.SIXES] = _score_upper(dice_values, 6)

	# Lower section
	scores[YahtzeeScorecard.Category.THREE_OF_A_KIND] = _score_n_of_a_kind(counts, 3, total_sum)
	scores[YahtzeeScorecard.Category.FOUR_OF_A_KIND] = _score_n_of_a_kind(counts, 4, total_sum)
	scores[YahtzeeScorecard.Category.FULL_HOUSE] = _score_full_house(counts)
	scores[YahtzeeScorecard.Category.SMALL_STRAIGHT] = _score_small_straight(dice_values)
	scores[YahtzeeScorecard.Category.LARGE_STRAIGHT] = _score_large_straight(dice_values)
	scores[YahtzeeScorecard.Category.YAHTZEE] = _score_yahtzee(counts)
	scores[YahtzeeScorecard.Category.CHANCE] = total_sum

	return scores


static func _count_values(dice_values: Array) -> Dictionary:
	var counts: Dictionary = {}
	for value in dice_values:
		counts[value] = counts.get(value, 0) + 1
	return counts


static func _sum_values(dice_values: Array) -> int:
	var total: int = 0
	for value in dice_values:
		total += value
	return total


static func _score_upper(dice_values: Array, target: int) -> int:
	## Sum of all dice showing the target number
	var total: int = 0
	for value in dice_values:
		if value == target:
			total += target
	return total


static func _score_n_of_a_kind(counts: Dictionary, n: int, total_sum: int) -> int:
	## Returns sum of all dice if n+ matching, else 0
	for value in counts:
		if counts[value] >= n:
			return total_sum
	return 0


static func _score_full_house(counts: Dictionary) -> int:
	## 25 points for 3 of one kind + 2 of another
	var has_three: bool = false
	var has_two: bool = false

	for value in counts:
		if counts[value] >= 3:
			has_three = true
		elif counts[value] >= 2:
			has_two = true

	# With 7 dice, we can have 3+2+2, 3+3+1, 4+2+1, 4+3, 5+2, etc.
	# Check for at least one group of 3+ and another group of 2+
	var groups_of_3_plus: int = 0
	var groups_of_2_plus: int = 0

	for value in counts:
		if counts[value] >= 3:
			groups_of_3_plus += 1
		if counts[value] >= 2:
			groups_of_2_plus += 1

	# Need at least one 3+ and at least two 2+ groups (the 3+ counts as a 2+)
	if groups_of_3_plus >= 1 and groups_of_2_plus >= 2:
		return 25

	return 0


static func _score_small_straight(dice_values: Array) -> int:
	## 30 points for 4 consecutive (1-2-3-4, 2-3-4-5, or 3-4-5-6)
	var unique_sorted := _get_unique_sorted(dice_values)

	if _has_consecutive_run(unique_sorted, 4):
		return 30

	return 0


static func _score_large_straight(dice_values: Array) -> int:
	## 40 points for 5 consecutive (1-2-3-4-5 or 2-3-4-5-6)
	var unique_sorted := _get_unique_sorted(dice_values)

	if _has_consecutive_run(unique_sorted, 5):
		return 40

	return 0


static func _get_unique_sorted(dice_values: Array) -> Array:
	var unique: Dictionary = {}
	for value in dice_values:
		unique[value] = true
	var result: Array = unique.keys()
	result.sort()
	return result


static func _has_consecutive_run(sorted_unique: Array, run_length: int) -> bool:
	if sorted_unique.size() < run_length:
		return false

	var consecutive: int = 1
	for i in range(1, sorted_unique.size()):
		if sorted_unique[i] == sorted_unique[i - 1] + 1:
			consecutive += 1
			if consecutive >= run_length:
				return true
		else:
			consecutive = 1

	return false


static func _score_yahtzee(counts: Dictionary) -> int:
	## 50 points for 5+ of a kind
	for value in counts:
		if counts[value] >= 5:
			return 50
	return 0
