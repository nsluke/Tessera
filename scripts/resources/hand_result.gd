class_name HandResult
extends RefCounted
## Result of scoring a hand of dice

var hand_name: String
var bonus: int
var base: int
var multiplier: int
var score: int
var lowest_value: int
var sum_total: int


func _init(p_hand_name: String = "", p_bonus: int = 0) -> void:
	hand_name = p_hand_name
	bonus = p_bonus


func to_dict() -> Dictionary:
	return {
		"score": score,
		"hand_name": hand_name,
		"base": base,
		"mult": multiplier,
		"bonus": bonus,
		"lowest": lowest_value,
		"sum": sum_total
	}
