extends Node
## Global game configuration - stores settings between scenes

var selected_bag: BagData = null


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
