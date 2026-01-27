class_name ArtifactManager
extends Node
## Manages owned artifacts and their effects

signal artifact_acquired(artifact: ArtifactData)
signal unique_die_acquired(die_data: UniqueDieData)

var owned_artifacts: Array[ArtifactData] = []
var owned_unique_dice: Array[UniqueDieData] = []

# All available artifacts for the shop pool
var _artifact_pool: Array[ArtifactData] = []
var _rng: RandomNumberGenerator


func _ready() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.randomize()
	_initialize_artifact_pool()


func _initialize_artifact_pool() -> void:
	# Common artifacts (rarity 1)
	_add_artifact_to_pool("lucky_penny", "Lucky Penny", "Gain +5 coins per subround", 1, 1,
		ArtifactData.EffectType.PASSIVE, {"coins_per_subround": 5})

	_add_artifact_to_pool("pair_bonus", "Pair Mastery", "+1 multiplier for Pairs", 1, 1,
		ArtifactData.EffectType.PASSIVE, {"hand_type_bonus": {"hand_type": 1, "bonus": 1}})

	_add_artifact_to_pool("two_pair_bonus", "Double Trouble", "+1 multiplier for Two Pair", 1, 1,
		ArtifactData.EffectType.PASSIVE, {"hand_type_bonus": {"hand_type": 2, "bonus": 1}})

	_add_artifact_to_pool("reroll_token", "Reroll Token", "+1 reroll per subround", 1, 1,
		ArtifactData.EffectType.RESOURCE, {"bonus_rerolls": 1})

	_add_artifact_to_pool("discard_token", "Discard Token", "+1 discard per subround", 1, 1,
		ArtifactData.EffectType.RESOURCE, {"bonus_discards": 1})

	# Uncommon artifacts (rarity 2)
	_add_artifact_to_pool("d4_mastery", "D4 Mastery", "+1 to all d4 rolls", 1, 2,
		ArtifactData.EffectType.PASSIVE, {"die_faces_bonus": {"faces": 4, "bonus": 1}})

	_add_artifact_to_pool("d6_mastery", "D6 Mastery", "+1 to all d6 rolls", 1, 2,
		ArtifactData.EffectType.PASSIVE, {"die_faces_bonus": {"faces": 6, "bonus": 1}})

	_add_artifact_to_pool("extra_hand", "Extra Hand", "+1 hand per subround", 1, 2,
		ArtifactData.EffectType.RESOURCE, {"bonus_hands": 1})

	_add_artifact_to_pool("three_kind_bonus", "Triple Threat", "+2 multiplier for Three of a Kind", 1, 2,
		ArtifactData.EffectType.PASSIVE, {"hand_type_bonus": {"hand_type": 3, "bonus": 2}})

	_add_artifact_to_pool("straight_bonus", "Road Runner", "+2 multiplier for Straights", 1, 2,
		ArtifactData.EffectType.PASSIVE, {"hand_type_bonus": {"hand_type": 4, "bonus": 2}})

	# Rare artifacts (rarity 3)
	_add_artifact_to_pool("full_house_bonus", "Full House Special", "+3 multiplier for Full House", 1, 3,
		ArtifactData.EffectType.PASSIVE, {"hand_type_bonus": {"hand_type": 5, "bonus": 3}})

	_add_artifact_to_pool("four_kind_bonus", "Quad Master", "+4 multiplier for Four of a Kind", 1, 3,
		ArtifactData.EffectType.PASSIVE, {"hand_type_bonus": {"hand_type": 6, "bonus": 4}})

	_add_artifact_to_pool("score_boost", "Score Amplifier", "1.1x score multiplier", 1, 3,
		ArtifactData.EffectType.PASSIVE, {"score_multiplier": 1.1})

	_add_artifact_to_pool("big_spender", "Big Spender", "+15 coins per subround", 1, 3,
		ArtifactData.EffectType.PASSIVE, {"coins_per_subround": 15})

	# Unique dice artifacts
	_add_unique_die_artifact("golden_d6", "Golden d6", "A d6 that grants +10 coins when scored", 1, 2,
		_create_unique_die(6, "Golden d6", UniqueDieData.DieEffect.TRIGGER, 10,
			UniqueDieData.TriggerType.BONUS_COINS, 1.0, Color(0.9, 0.8, 0.2)))

	_add_unique_die_artifact("heavy_d8", "Heavy d8", "A d8 with +2 to all rolls", 1, 2,
		_create_unique_die(8, "Heavy d8", UniqueDieData.DieEffect.VALUE_MOD, 2,
			UniqueDieData.TriggerType.BONUS_COINS, 1.0, Color(0.4, 0.8, 0.4)))

	_add_unique_die_artifact("heavy_d20", "Heavy d20", "A d20 with +2 to all rolls", 1, 3,
		_create_unique_die(20, "Heavy d20", UniqueDieData.DieEffect.VALUE_MOD, 2,
			UniqueDieData.TriggerType.BONUS_COINS, 1.0, Color(0.9, 0.7, 0.3)))

	_add_unique_die_artifact("wild_d8", "Wild d8", "A d8 that counts as any value for hands", 1, 3,
		_create_unique_die(8, "Wild d8", UniqueDieData.DieEffect.WILD, 0,
			UniqueDieData.TriggerType.BONUS_COINS, 1.0, Color(0.8, 0.3, 0.8)))

	_add_unique_die_artifact("lucky_d6", "Lucky d6", "A d6 with 50% chance to grant +1 reroll", 1, 2,
		_create_unique_die(6, "Lucky d6", UniqueDieData.DieEffect.TRIGGER, 1,
			UniqueDieData.TriggerType.BONUS_REROLL, 0.5, Color(0.3, 0.8, 0.9)))


func _add_artifact_to_pool(id: String, artifact_name: String, desc: String, cost: int,
		rarity: int, effect_type: ArtifactData.EffectType, effect_data: Dictionary) -> void:
	var artifact = ArtifactData.new()
	artifact.id = id
	artifact.name = artifact_name
	artifact.description = desc
	artifact.cost = cost
	artifact.rarity = rarity
	artifact.effect_type = effect_type
	artifact.effect_data = effect_data
	_artifact_pool.append(artifact)


func _create_unique_die(faces: int, die_name: String, effect: UniqueDieData.DieEffect,
		value: int, trigger: UniqueDieData.TriggerType, chance: float, die_color: Color) -> UniqueDieData:
	var die = UniqueDieData.new()
	die.faces = faces
	die.special_name = die_name
	die.effect_type = effect
	die.effect_value = value
	die.trigger_type = trigger
	die.trigger_chance = chance
	die.color = die_color
	return die


func _add_unique_die_artifact(id: String, artifact_name: String, desc: String, cost: int,
		rarity: int, die_data: UniqueDieData) -> void:
	var artifact = ArtifactData.new()
	artifact.id = id
	artifact.name = artifact_name
	artifact.description = desc
	artifact.cost = cost
	artifact.rarity = rarity
	artifact.effect_type = ArtifactData.EffectType.DICE
	artifact.effect_data = {"unique_die": die_data}
	_artifact_pool.append(artifact)


func acquire_artifact(artifact: ArtifactData) -> void:
	owned_artifacts.append(artifact)

	# Handle dice artifacts specially
	if artifact.effect_type == ArtifactData.EffectType.DICE:
		var die_data = artifact.effect_data.get("unique_die") as UniqueDieData
		if die_data:
			owned_unique_dice.append(die_data)
			unique_die_acquired.emit(die_data)

	artifact_acquired.emit(artifact)


func generate_shop_items(count: int) -> Array[ArtifactData]:
	var available = _artifact_pool.filter(func(a): return not _is_artifact_owned(a))

	# Shuffle and pick
	available.shuffle()

	var items: Array[ArtifactData] = []
	for i in range(mini(count, available.size())):
		items.append(available[i])

	return items


func _is_artifact_owned(artifact: ArtifactData) -> bool:
	for owned in owned_artifacts:
		if owned.id == artifact.id:
			return true
	return false


# Resource bonus getters
func get_bonus_hands() -> int:
	var bonus = 0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.RESOURCE:
			bonus += artifact.effect_data.get("bonus_hands", 0)
	return bonus


func get_bonus_discards() -> int:
	var bonus = 0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.RESOURCE:
			bonus += artifact.effect_data.get("bonus_discards", 0)
	return bonus


func get_bonus_rerolls() -> int:
	var bonus = 0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.RESOURCE:
			bonus += artifact.effect_data.get("bonus_rerolls", 0)
	return bonus


func get_bonus_coins_per_subround() -> int:
	var bonus = 0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.PASSIVE:
			bonus += artifact.effect_data.get("coins_per_subround", 0)
	return bonus


# Die value modifier (based on die faces)
func get_die_value_modifier(die_faces: int) -> int:
	var bonus = 0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.PASSIVE:
			var die_bonus = artifact.effect_data.get("die_faces_bonus", {})
			if die_bonus.get("faces", 0) == die_faces:
				bonus += die_bonus.get("bonus", 0)
	return bonus


# Hand type bonus multiplier
func get_hand_type_bonus(hand_type: int) -> int:
	var bonus = 0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.PASSIVE:
			var hand_bonus = artifact.effect_data.get("hand_type_bonus", {})
			if hand_bonus.get("hand_type", -1) == hand_type:
				bonus += hand_bonus.get("bonus", 0)
	return bonus


# Score multiplier (multiplicative)
func get_score_multiplier() -> float:
	var multiplier = 1.0
	for artifact in owned_artifacts:
		if artifact.effect_type == ArtifactData.EffectType.PASSIVE:
			var mult = artifact.effect_data.get("score_multiplier", 1.0)
			multiplier *= mult
	return multiplier


# Process trigger effects for unique dice and return bonus resources
func process_trigger_effects(dice_data: Array, rng: RandomNumberGenerator) -> Dictionary:
	var bonuses = {
		"coins": 0,
		"rerolls": 0,
		"score_multiplier": 1.0
	}

	for data in dice_data:
		if data is UniqueDieData:
			var unique = data as UniqueDieData
			if unique.check_trigger(rng):
				match unique.trigger_type:
					UniqueDieData.TriggerType.BONUS_COINS:
						bonuses["coins"] += unique.effect_value
					UniqueDieData.TriggerType.BONUS_REROLL:
						bonuses["rerolls"] += unique.effect_value
					UniqueDieData.TriggerType.SCORE_MULTIPLIER:
						bonuses["score_multiplier"] *= unique.effect_value

	return bonuses


# Get all unique dice that should be added to the bag
func get_unique_dice_for_bag() -> Array[UniqueDieData]:
	return owned_unique_dice


# Check if any die in the array is wild
func has_wild_dice(dice_data: Array) -> bool:
	for data in dice_data:
		if data is UniqueDieData and data.is_wild():
			return true
	return false


# Reset for new game
func reset() -> void:
	owned_artifacts.clear()
	owned_unique_dice.clear()
