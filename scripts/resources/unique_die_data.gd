class_name UniqueDieData
extends DieData
## Extended die data for unique dice with special effects

enum DieEffect {
	NONE,        # No special effect (standard die)
	VALUE_MOD,   # Always roll +X or weighted faces
	TRIGGER,     # Grants bonus on roll (rerolls, coins, score mult)
	WILD         # Counts as any value for hand detection
}

@export var special_name: String
@export var effect_type: DieEffect = DieEffect.NONE
@export var effect_value: int = 0  # Modifier value (e.g., +2 for VALUE_MOD)
@export_range(0.0, 1.0) var trigger_chance: float = 1.0  # For trigger effects

# Effect-specific data:
# VALUE_MOD:
#   effect_value = bonus to add to rolls (e.g., +2)
#
# TRIGGER:
#   effect_value = amount (coins, rerolls, or score mult percentage)
#   trigger_chance = probability of trigger (0.0-1.0)
#   Additional properties set via _trigger_type
#
# WILD:
#   No additional properties needed - handled in hand detection

enum TriggerType {
	BONUS_COINS,
	BONUS_REROLL,
	SCORE_MULTIPLIER
}

@export var trigger_type: TriggerType = TriggerType.BONUS_COINS


func roll(rng: RandomNumberGenerator) -> int:
	var base_roll = super.roll(rng)

	# Apply value modifier if applicable
	if effect_type == DieEffect.VALUE_MOD:
		base_roll = clampi(base_roll + effect_value, 1, faces)

	return base_roll


func is_wild() -> bool:
	return effect_type == DieEffect.WILD


func check_trigger(rng: RandomNumberGenerator) -> bool:
	if effect_type != DieEffect.TRIGGER:
		return false
	return rng.randf() <= trigger_chance


func get_display_name() -> String:
	if special_name.is_empty():
		return "d%d" % faces
	return special_name


func get_effect_description() -> String:
	match effect_type:
		DieEffect.VALUE_MOD:
			var sign = "+" if effect_value >= 0 else ""
			return "%s%d to all rolls" % [sign, effect_value]
		DieEffect.TRIGGER:
			var chance_text = ""
			if trigger_chance < 1.0:
				chance_text = "%d%% chance: " % int(trigger_chance * 100)
			match trigger_type:
				TriggerType.BONUS_COINS:
					return "%s+%d coins when scored" % [chance_text, effect_value]
				TriggerType.BONUS_REROLL:
					return "%s+%d reroll when scored" % [chance_text, effect_value]
				TriggerType.SCORE_MULTIPLIER:
					return "%sx%d score multiplier" % [chance_text, effect_value]
		DieEffect.WILD:
			return "Counts as any value"
		_:
			return ""
	return ""
