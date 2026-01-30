extends Node
## Singleton managing Vulcan game mode: dice rolling, resource collection, upgrades
## This is the single source of truth for all Vulcan game state.
## Access via the autoload: VulcanManager.roll_dice(), VulcanManager.get_tray(), etc.

# State change signals - UI should react to these
signal state_changed(new_state: GameState)
signal resources_changed(pool: ResourcePool)
signal hands_changed(remaining: int, total: int)
signal round_changed(round_num: int, subround_num: int)
signal target_changed(target: int)
signal roll_complete(faces: Array[DieFace])
signal tray_changed(tray_dice: Array[VulcanDieData])
signal game_over(won: bool)
signal run_started()
signal run_ended()

enum GameState { INACTIVE, IDLE, ROLLING, SCORED, SHOP, GAME_OVER }

const HANDS_PER_SUBROUND: int = 6
const TOTAL_ROUNDS: int = 7
const SUBROUNDS_PER_ROUND: int = 4
const TRAY_SIZE: int = 3

# Run state
var is_run_active: bool = false
var current_state: GameState = GameState.INACTIVE
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var seed_value: int = 0

# Dice - bag/tray/graveyard cycling (like Standard mode)
var all_dice: Array[VulcanDieData] = []  # All owned dice
var bag: Array[VulcanDieData] = []  # Dice available to draw
var tray: Array[VulcanDieData] = []  # Current hand (3 dice)
var graveyard: Array[VulcanDieData] = []  # Used dice waiting to recycle
var current_faces: Array[DieFace] = []

# Resources
var resource_pool: ResourcePool = ResourcePool.new()

# Round tracking
var current_round: int = 1
var current_subround: int = 1
var hands_remaining: int = HANDS_PER_SUBROUND
var target_pentacles: int = 5

# Configuration from bag
var starting_target: int = 5
var target_increment: int = 3


func _ready() -> void:
	pass


func start_run(bag_data: BagData, seed: int = 0) -> void:
	## Start a new Vulcan run. Call this when player selects Vulcan bag.
	seed_value = seed if seed != 0 else randi()
	rng.seed = seed_value

	# Load config from bag_data
	if bag_data.mode_config.has("starting_target"):
		starting_target = bag_data.mode_config["starting_target"]
	if bag_data.mode_config.has("target_increment"):
		target_increment = bag_data.mode_config["target_increment"]

	is_run_active = true
	_setup_new_game()
	run_started.emit()


func end_run() -> void:
	## End the current run. Call when returning to menu.
	is_run_active = false
	_change_state(GameState.INACTIVE)
	run_ended.emit()


func initialize(bag_data: BagData, seed: int = 0) -> void:
	## Deprecated: Use start_run() instead
	start_run(bag_data, seed)


func _setup_new_game() -> void:
	# Create starting dice (3 dice with default faces)
	all_dice.clear()
	bag.clear()
	tray.clear()
	graveyard.clear()

	for i in range(3):
		all_dice.append(VulcanDieData.create_default("die_%d" % i))

	# All dice start in the bag
	bag = all_dice.duplicate()

	# Reset state
	resource_pool.reset()
	current_round = 1
	current_subround = 1
	hands_remaining = HANDS_PER_SUBROUND
	target_pentacles = starting_target

	# Draw initial tray
	_draw_to_tray()

	_change_state(GameState.IDLE)
	_emit_all_updates()


func _draw_to_tray() -> void:
	## Draw dice from bag to fill tray up to TRAY_SIZE
	tray.clear()

	while tray.size() < TRAY_SIZE and (bag.size() > 0 or graveyard.size() > 0):
		if bag.is_empty():
			_shuffle_graveyard_to_bag()

		if bag.is_empty():
			break

		# Draw random die from bag
		var index := rng.randi_range(0, bag.size() - 1)
		var die := bag[index]
		bag.remove_at(index)
		tray.append(die)

	tray_changed.emit(tray)


func _shuffle_graveyard_to_bag() -> void:
	## Move all graveyard dice back to bag
	bag.append_array(graveyard)
	graveyard.clear()


func _return_tray_to_graveyard() -> void:
	## Move current tray dice to graveyard after scoring
	graveyard.append_array(tray)
	tray.clear()


func roll_dice() -> Array[DieFace]:
	if not can_roll():
		return []

	_change_state(GameState.ROLLING)

	current_faces.clear()
	for die in tray:
		var face := die.roll(rng)
		current_faces.append(face)

	roll_complete.emit(current_faces)
	
	return current_faces


func score_roll() -> void:
	if not can_score():
		return

	# Collect resources from current faces
	for face in current_faces:
		resource_pool.add(face.resource_type, face.value)

	resources_changed.emit(resource_pool)

	# Return dice to graveyard
	_return_tray_to_graveyard()

	# Use a hand
	hands_remaining -= 1
	hands_changed.emit(hands_remaining, HANDS_PER_SUBROUND)

	# Check end conditions (may change state to GAME_OVER or advance subround)
	_check_subround_end()

	# If game continues, draw new dice and return to IDLE for next roll
	if current_state != GameState.GAME_OVER and hands_remaining > 0:
		_draw_to_tray()
		_change_state(GameState.IDLE)


func _check_subround_end() -> void:
	if hands_remaining <= 0:
		# Subround over - check if target met
		if resource_pool.pentacles >= target_pentacles:
			_advance_subround()
		else:
			_game_over(false)


func _advance_subround() -> void:
	current_subround += 1

	if current_subround > SUBROUNDS_PER_ROUND:
		current_subround = 1
		current_round += 1

		if current_round > TOTAL_ROUNDS:
			_game_over(true)
			return

	# Reset for new subround (keep dice upgrades!)
	hands_remaining = HANDS_PER_SUBROUND
	resource_pool.reset()
	target_pentacles = _calculate_target()

	# Reset bag cycling - all dice back to bag
	bag.clear()
	tray.clear()
	graveyard.clear()
	bag = all_dice.duplicate()
	_draw_to_tray()

	_change_state(GameState.IDLE)
	_emit_all_updates()


func _calculate_target() -> int:
	# Simple linear scaling: 5, 8, 11, 14, ...
	var subround_index := (current_round - 1) * SUBROUNDS_PER_ROUND + (current_subround - 1)
	return starting_target + (subround_index * target_increment)


func _game_over(won: bool) -> void:
	_change_state(GameState.GAME_OVER)
	game_over.emit(won)


func _change_state(new_state: GameState) -> void:
	current_state = new_state
	state_changed.emit(new_state)


func _emit_all_updates() -> void:
	resources_changed.emit(resource_pool)
	hands_changed.emit(hands_remaining, HANDS_PER_SUBROUND)
	round_changed.emit(current_round, current_subround)
	target_changed.emit(target_pentacles)


# --- Upgrade Methods ---

func upgrade_face_type(die_index: int, face_index: int, new_type: BagData.ResourceType, cost: Dictionary) -> bool:
	if not resource_pool.spend_cost(cost):
		return false

	if die_index < 0 or die_index >= all_dice.size():
		return false

	all_dice[die_index].upgrade_face_type(face_index, new_type)
	resources_changed.emit(resource_pool)
	return true


func upgrade_face_value(die_index: int, face_index: int, cost: Dictionary) -> bool:
	if not resource_pool.spend_cost(cost):
		return false

	if die_index < 0 or die_index >= all_dice.size():
		return false

	all_dice[die_index].upgrade_face_value(face_index)
	resources_changed.emit(resource_pool)
	return true


func buy_new_die(cost: Dictionary) -> bool:
	if not resource_pool.spend_cost(cost):
		return false

	var new_die := VulcanDieData.create_default("die_%d" % all_dice.size())
	all_dice.append(new_die)
	bag.append(new_die)  # New dice go directly to bag
	resources_changed.emit(resource_pool)
	return true


# --- Getters ---

func get_dice() -> Array[VulcanDieData]:
	return all_dice


func get_tray() -> Array[VulcanDieData]:
	return tray


func get_resource_pool() -> ResourcePool:
	return resource_pool


func get_target() -> int:
	return target_pentacles


func can_roll() -> bool:
	# Can only roll when in IDLE state (not inactive, rolling, or game over)
	return current_state == GameState.IDLE


func can_score() -> bool:
	# Can only score after rolling
	return current_state == GameState.ROLLING


func is_game_over() -> bool:
	return current_state == GameState.GAME_OVER
