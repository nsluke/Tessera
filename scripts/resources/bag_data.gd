class_name BagData
extends Resource
## Defines a starting bag configuration for the game

## Game mode determines which rules and UI to use
enum GameMode {
	STANDARD,   # Original Tessera: (Sum - Lowest) × Multiplier scoring
	YAHTZEE,    # Category-based scoring
	VULCAN      # Resource collection + die face upgrades
}

## Scoring type determines how points are calculated
enum ScoringType {
	HAND_TYPES,     # Standard: detect pairs, straights, etc.
	CATEGORIES,     # Yahtzee: fill category slots
	RESOURCES       # Vulcan: collect resource types
}

## Resource types for Vulcan mode
enum ResourceType {
	PENTACLES,  # Win condition resource
	DIAMONDS,   # Upgrade currency
	LEAVES,     # Upgrade currency
	COINS       # Upgrade currency
}

@export var id: String
@export var name: String
@export_multiline var description: String
@export var icon: String = "🎲"  # Emoji or text icon

# Dice configuration: faces -> count
@export var dice_config: Dictionary = {
	4: 4,
	6: 4,
	8: 4,
	10: 4,
	12: 4,
	20: 4
}

@export var unlocked: bool = true  # Whether this bag is available to select

# Game mode configuration
@export var game_mode: GameMode = GameMode.STANDARD
@export var scoring_type: ScoringType = ScoringType.HAND_TYPES
@export var tray_size: int = 7  # How many dice in hand
@export var hands_per_subround: int = 3  # Scoring attempts
@export var discards_per_subround: int = 2  # Discard actions
@export var rerolls_per_subround: int = 2  # Reroll actions
@export var shop_always_open: bool = false  # Can access shop anytime

# Mode-specific configuration (e.g., Vulcan target curve)
@export var mode_config: Dictionary = {}


func get_total_dice() -> int:
	var total := 0
	for count in dice_config.values():
		total += count
	return total


func get_dice_summary() -> String:
	var parts: Array[String] = []
	for faces in dice_config.keys():
		var count: int = dice_config[faces]
		if count > 0:
			parts.append("%dx d%d" % [count, faces])
	return ", ".join(parts)
