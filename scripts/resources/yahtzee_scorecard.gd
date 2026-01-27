class_name YahtzeeScorecard
extends RefCounted
## Tracks filled categories and scores for a Yahtzee round

enum Category {
	# Upper section
	ONES,
	TWOS,
	THREES,
	FOURS,
	FIVES,
	SIXES,
	# Lower section
	THREE_OF_A_KIND,
	FOUR_OF_A_KIND,
	FULL_HOUSE,
	SMALL_STRAIGHT,
	LARGE_STRAIGHT,
	YAHTZEE,
	CHANCE
}

const UPPER_CATEGORIES: Array = [
	Category.ONES,
	Category.TWOS,
	Category.THREES,
	Category.FOURS,
	Category.FIVES,
	Category.SIXES
]

const LOWER_CATEGORIES: Array = [
	Category.THREE_OF_A_KIND,
	Category.FOUR_OF_A_KIND,
	Category.FULL_HOUSE,
	Category.SMALL_STRAIGHT,
	Category.LARGE_STRAIGHT,
	Category.YAHTZEE,
	Category.CHANCE
]

const CATEGORY_NAMES: Dictionary = {
	Category.ONES: "Ones",
	Category.TWOS: "Twos",
	Category.THREES: "Threes",
	Category.FOURS: "Fours",
	Category.FIVES: "Fives",
	Category.SIXES: "Sixes",
	Category.THREE_OF_A_KIND: "Three of a Kind",
	Category.FOUR_OF_A_KIND: "Four of a Kind",
	Category.FULL_HOUSE: "Full House",
	Category.SMALL_STRAIGHT: "Small Straight",
	Category.LARGE_STRAIGHT: "Large Straight",
	Category.YAHTZEE: "Yahtzee",
	Category.CHANCE: "Chance"
}

# Upper bonus threshold adjusted for 7 dice
const UPPER_BONUS_THRESHOLD: int = 88
const UPPER_BONUS_VALUE: int = 35

# Score storage: Category -> score (-1 if unfilled)
var scores: Dictionary = {}


func _init() -> void:
	reset()


func reset() -> void:
	scores.clear()
	for category in Category.values():
		scores[category] = -1


func is_category_available(category: Category) -> bool:
	return scores[category] == -1


func get_available_categories() -> Array:
	var available: Array = []
	for category in Category.values():
		if is_category_available(category):
			available.append(category)
	return available


func fill_category(category: Category, score: int) -> void:
	scores[category] = score


func get_score(category: Category) -> int:
	return scores[category]


func get_upper_total() -> int:
	var total: int = 0
	for category in UPPER_CATEGORIES:
		var score: int = scores[category]
		if score > 0:
			total += score
	return total


func get_upper_bonus() -> int:
	if get_upper_total() >= UPPER_BONUS_THRESHOLD:
		return UPPER_BONUS_VALUE
	return 0


func get_lower_total() -> int:
	var total: int = 0
	for category in LOWER_CATEGORIES:
		var score: int = scores[category]
		if score > 0:
			total += score
	return total


func get_grand_total() -> int:
	return get_upper_total() + get_upper_bonus() + get_lower_total()


func get_filled_count() -> int:
	var count: int = 0
	for category in Category.values():
		if scores[category] >= 0:
			count += 1
	return count


func is_complete() -> bool:
	return get_filled_count() == Category.size()


static func get_category_name(category: Category) -> String:
	return CATEGORY_NAMES.get(category, "Unknown")
