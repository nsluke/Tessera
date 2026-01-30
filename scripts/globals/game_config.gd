extends Node
## Global game configuration - stores settings between scenes

var selected_bag: BagData = null

# =============================================================================
# SCORING ANIMATION SPEED
# =============================================================================
# Available speed multipliers for scoring animations
const SCORE_SPEED_OPTIONS: Array[float] = [0.5, 1.0, 2.0, 4.0]
const SCORE_SPEED_LABELS: Array[String] = ["0.5x", "1x", "2x", "4x"]

# Current speed setting (index into SCORE_SPEED_OPTIONS)
var score_speed_index: int = 1  # Default to 1x


func get_score_speed() -> float:
	"""Returns the current scoring animation speed multiplier."""
	return SCORE_SPEED_OPTIONS[score_speed_index]


func get_score_speed_label() -> String:
	"""Returns the display label for current speed setting."""
	return SCORE_SPEED_LABELS[score_speed_index]


func cycle_score_speed() -> void:
	"""Cycles to the next speed setting."""
	score_speed_index = (score_speed_index + 1) % SCORE_SPEED_OPTIONS.size()


func set_score_speed_index(index: int) -> void:
	"""Sets speed by index (0-3 for 0.5x, 1x, 2x, 4x)."""
	score_speed_index = clampi(index, 0, SCORE_SPEED_OPTIONS.size() - 1)


func get_dice_config() -> Dictionary:
	if selected_bag:
		return selected_bag.dice_config
	# Default configuration if no bag selected
	return {
		4: 4,
		6: 4,
		8: 4,
		10: 4,
		12: 4,
		20: 4
	}


func get_game_mode() -> BagData.GameMode:
	if selected_bag:
		return selected_bag.game_mode
	return BagData.GameMode.STANDARD


func is_vulcan_mode() -> bool:
	return get_game_mode() == BagData.GameMode.VULCAN


func is_yahtzee_mode() -> bool:
	return get_game_mode() == BagData.GameMode.YAHTZEE


func is_standard_mode() -> bool:
	return get_game_mode() == BagData.GameMode.STANDARD
