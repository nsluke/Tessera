class_name GameManager
extends Node
## Main game controller handling state, bag, and game flow

enum GameState { IDLE, DRAW, ACTION, SCORING, CATEGORY_SELECT, RESULT, SHOP, GAME_OVER }

signal state_changed(new_state: GameState)
signal resources_changed(hands: int, discards: int, rerolls: int)
signal score_changed(round_score: int, target_score: int)
signal round_changed(round_num: int, subround_num: int)
signal coins_changed(new_amount: int)
signal shop_opened(coins: int, round_num: int, subround_num: int)
signal category_selection_requested(potential_scores: Dictionary, scorecard: YahtzeeScorecard)
signal yahtzee_mode_changed(is_yahtzee: bool)

const TOTAL_ROUNDS: int = 7
const SUBROUNDS_PER_ROUND: int = 4
const STARTING_HANDS: int = 3
const STARTING_DISCARDS: int = 2
const STARTING_REROLLS: int = 2

# Dice configuration: 4 of each type
const DICE_CONFIG: Dictionary = {
	4: 4,   # 4x d4
	6: 4,   # 4x d6
	8: 4,   # 4x d8
	10: 4,  # 4x d10
	12: 4,  # 4x d12
	20: 4   # 4x d20
}

var current_state: GameState = GameState.IDLE
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var seed_value: int = 0

# Dice pools
var bag: Array[DieData] = []
var graveyard: Array[DieData] = []

# Round tracking
var current_round: int = 1
var current_subround: int = 1
var round_score: int = 0
var target_score: int = 0

# Resources
var hands_remaining: int = STARTING_HANDS
var discards_remaining: int = STARTING_DISCARDS
var rerolls_remaining: int = STARTING_REROLLS

# Currency
var coins: int = 0

# References
var tray: Tray
var artifact_manager: ArtifactManager

# Preloaded dice data
var dice_resources: Dictionary = {}

# Yahtzee mode
var is_yahtzee_mode: bool = false
var yahtzee_scorecard: YahtzeeScorecard = null
var _pending_category_scores: Dictionary = {}


func _ready() -> void:
	_create_dice_resources()


func initialize(tray_ref: Tray, artifact_mgr: ArtifactManager = null, seed: int = 0) -> void:
	tray = tray_ref
	artifact_manager = artifact_mgr
	seed_value = seed if seed != 0 else randi()
	rng.seed = seed_value
	_setup_new_game()


func _create_dice_resources() -> void:
	for faces in [4, 6, 8, 10, 12, 20]:
		var die_data := DieData.new()
		die_data.faces = faces
		dice_resources[faces] = die_data


func _setup_new_game() -> void:
	coins = 0
	coins_changed.emit(coins)
	if artifact_manager:
		artifact_manager.reset()

	# Check for Yahtzee mode
	_check_yahtzee_mode()

	_fill_bag()
	current_round = 1
	current_subround = 1
	_start_subround()


func _check_yahtzee_mode() -> void:
	var was_yahtzee := is_yahtzee_mode
	is_yahtzee_mode = GameConfig.selected_bag != null and GameConfig.selected_bag.game_mode == BagData.GameMode.YAHTZEE

	if is_yahtzee_mode:
		yahtzee_scorecard = YahtzeeScorecard.new()
	else:
		yahtzee_scorecard = null

	if was_yahtzee != is_yahtzee_mode:
		yahtzee_mode_changed.emit(is_yahtzee_mode)


func get_subrounds_per_round() -> int:
	return 7 if is_yahtzee_mode else SUBROUNDS_PER_ROUND


func _fill_bag() -> void:
	bag.clear()
	var dice_config := GameConfig.get_dice_config()
	for faces in dice_config:
		var count: int = dice_config[faces]
		for i in range(count):
			bag.append(dice_resources[faces])
	_shuffle_bag()


func _shuffle_bag() -> void:
	# Fisher-Yates shuffle using seeded RNG
	for i in range(bag.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := bag[i]
		bag[i] = bag[j]
		bag[j] = temp


func _return_graveyard_to_bag() -> void:
	bag.append_array(graveyard)
	graveyard.clear()
	_shuffle_bag()


func _calculate_target_score() -> int:
	# Exponential scaling: base * (round * subround multiplier)
	var base_score: int = 100
	var round_mult: float = pow(1.5, current_round - 1)
	var subround_mult: float = 1.0 + (current_subround - 1) * 0.25
	return int(base_score * round_mult * subround_mult)


func _start_subround() -> void:
	hands_remaining = STARTING_HANDS
	discards_remaining = STARTING_DISCARDS
	rerolls_remaining = STARTING_REROLLS

	# Apply artifact resource bonuses
	if artifact_manager:
		hands_remaining += artifact_manager.get_bonus_hands()
		discards_remaining += artifact_manager.get_bonus_discards()
		rerolls_remaining += artifact_manager.get_bonus_rerolls()

	round_score = 0
	target_score = _calculate_target_score()

	round_changed.emit(current_round, current_subround)
	resources_changed.emit(hands_remaining, discards_remaining, rerolls_remaining)
	score_changed.emit(round_score, target_score)

	draw_dice()


func draw_dice() -> void:
	_change_state(GameState.DRAW)

	# Fill tray to 7 dice
	while tray.count() < Tray.MAX_DICE:
		if bag.is_empty():
			_return_graveyard_to_bag()

		if bag.is_empty():
			# No dice left anywhere - should not happen in normal play
			break

		var die_data: DieData = bag.pop_back()
		tray.add_die(die_data, rng)

	_change_state(GameState.ACTION)


func action_discard() -> bool:
	if discards_remaining <= 0:
		return false

	if tray.selected_count() == 0:
		return false

	# Move selected dice to graveyard
	var selected_data := tray.get_selected_dice_data()
	for die in tray.selected_dice.duplicate():
		graveyard.append(die.die_data)
		tray.remove_die(die)

	discards_remaining -= 1
	resources_changed.emit(hands_remaining, discards_remaining, rerolls_remaining)

	# Draw and roll new dice
	draw_dice()
	return true


func action_reroll() -> bool:
	if rerolls_remaining <= 0:
		return false

	if tray.selected_count() != 1:
		return false  # Must select exactly 1 die

	# Reroll the selected die
	tray.roll_selected(rng)
	tray.deselect_all()

	rerolls_remaining -= 1
	resources_changed.emit(hands_remaining, discards_remaining, rerolls_remaining)
	return true


func action_score() -> Dictionary:
	if hands_remaining <= 0:
		return {}

	_change_state(GameState.SCORING)

	# Get values - use non-wild values for hand detection, all values for sum
	var all_values := tray.get_values()
	var non_wild_values := tray.get_non_wild_values()
	var wild_count := tray.get_wild_count()

	# Calculate score with artifact bonuses and wild dice
	var result := ScoreManager.calculate_score(all_values, artifact_manager, wild_count)

	# Process trigger effects from unique dice
	if artifact_manager:
		var dice_data := tray.get_dice_data()
		var trigger_bonuses := artifact_manager.process_trigger_effects(dice_data, rng)
		if trigger_bonuses["coins"] > 0:
			coins += trigger_bonuses["coins"]
			coins_changed.emit(coins)
		if trigger_bonuses["rerolls"] > 0:
			rerolls_remaining += trigger_bonuses["rerolls"]
		if trigger_bonuses["score_multiplier"] != 1.0:
			result["score"] = int(result["score"] * trigger_bonuses["score_multiplier"])

	round_score += result["score"] as int
	hands_remaining -= 1

	# Move all dice to graveyard
	for die in tray.dice.duplicate():
		graveyard.append(die.die_data)
		tray.remove_die(die)

	resources_changed.emit(hands_remaining, discards_remaining, rerolls_remaining)
	score_changed.emit(round_score, target_score)

	_change_state(GameState.RESULT)
	_check_round_end()

	return result


# Stored data for animated scoring
var _pending_dice_data: Array[DieData] = []


func action_score_no_remove() -> Dictionary:
	## Calculates score but doesn't remove dice (for animated scoring)
	if hands_remaining <= 0:
		return {}

	# Store dice data for later graveyard
	_pending_dice_data.clear()
	for die in tray.dice:
		_pending_dice_data.append(die.die_data)

	# Branch to Yahtzee flow if in Yahtzee mode
	if is_yahtzee_mode:
		return _action_score_yahtzee()

	_change_state(GameState.SCORING)

	# Get values - use non-wild values for hand detection, all values for sum
	var all_values := tray.get_values()
	var wild_count := tray.get_wild_count()

	# Calculate score with artifact bonuses and wild dice
	var result := ScoreManager.calculate_score(all_values, artifact_manager, wild_count)

	# Process trigger effects from unique dice
	if artifact_manager:
		var dice_data := tray.get_dice_data()
		var trigger_bonuses := artifact_manager.process_trigger_effects(dice_data, rng)
		if trigger_bonuses["coins"] > 0:
			coins += trigger_bonuses["coins"]
			coins_changed.emit(coins)
		if trigger_bonuses["rerolls"] > 0:
			rerolls_remaining += trigger_bonuses["rerolls"]
		if trigger_bonuses["score_multiplier"] != 1.0:
			result["score"] = int(result["score"] * trigger_bonuses["score_multiplier"])

	round_score += result["score"] as int
	hands_remaining -= 1

	resources_changed.emit(hands_remaining, discards_remaining, rerolls_remaining)
	score_changed.emit(round_score, target_score)

	return result


func _action_score_yahtzee() -> Dictionary:
	## Yahtzee mode: request category selection instead of immediate scoring
	_change_state(GameState.CATEGORY_SELECT)

	var all_values := tray.get_values()

	# Calculate potential scores for all categories
	_pending_category_scores = YahtzeeScoreManager.calculate_potential_scores(all_values)

	# Emit signal to open category selector
	category_selection_requested.emit(_pending_category_scores, yahtzee_scorecard)

	# Return empty result - actual scoring happens in select_yahtzee_category
	return {}


func select_yahtzee_category(category: YahtzeeScorecard.Category) -> Dictionary:
	## Called when player selects a Yahtzee category
	if current_state != GameState.CATEGORY_SELECT:
		return {}

	if not yahtzee_scorecard.is_category_available(category):
		return {}

	_change_state(GameState.SCORING)

	var score: int = _pending_category_scores.get(category, 0)
	yahtzee_scorecard.fill_category(category, score)

	round_score += score
	hands_remaining -= 1

	resources_changed.emit(hands_remaining, discards_remaining, rerolls_remaining)
	score_changed.emit(round_score, target_score)

	# Build result for scoring display
	var result: Dictionary = {
		"score": score,
		"category": category,
		"category_name": YahtzeeScorecard.get_category_name(category),
		"is_yahtzee": true
	}

	return result


func finish_scoring() -> void:
	## Called after scoring animation completes
	# Move stored dice data to graveyard
	graveyard.append_array(_pending_dice_data)
	_pending_dice_data.clear()

	_change_state(GameState.RESULT)
	_check_round_end()


func _check_round_end() -> void:
	if round_score >= target_score:
		# Success - advance to next subround/round
		_advance_subround()
	elif hands_remaining <= 0:
		# Failed - game over
		_change_state(GameState.GAME_OVER)
	else:
		# Continue playing
		draw_dice()


func _advance_subround() -> void:
	# Award coins before shop
	_award_subround_coins()

	# Transition to shop (don't immediately start next subround)
	_change_state(GameState.SHOP)
	shop_opened.emit(coins, current_round, current_subround)


func _award_subround_coins() -> void:
	# Base: 10 coins per subround completion
	var earned: int = 10

	# Hand type bonus from the last scoring hand
	# (hand_bonus is already tracked in round_score calculation)
	# Add bonus based on score achieved
	earned += int(round_score / 100)

	# Artifact bonus for coins per subround
	if artifact_manager:
		earned += artifact_manager.get_bonus_coins_per_subround()

	coins += earned
	coins_changed.emit(coins)


func continue_from_shop() -> void:
	# Called when player closes shop
	current_subround += 1

	var max_subrounds := get_subrounds_per_round()
	if current_subround > max_subrounds:
		# Apply Yahtzee upper bonus before resetting
		if is_yahtzee_mode and yahtzee_scorecard:
			var upper_bonus := yahtzee_scorecard.get_upper_bonus()
			if upper_bonus > 0:
				round_score += upper_bonus
				score_changed.emit(round_score, target_score)

		current_subround = 1
		current_round += 1

		# Reset Yahtzee scorecard for new round
		if is_yahtzee_mode and yahtzee_scorecard:
			yahtzee_scorecard.reset()

		if current_round > TOTAL_ROUNDS:
			# Won the game!
			_change_state(GameState.GAME_OVER)
			return

	_start_subround()


func _change_state(new_state: GameState) -> void:
	current_state = new_state
	state_changed.emit(new_state)


func get_score_preview() -> String:
	var values := tray.get_values()
	if values.is_empty():
		return ""
	var wild_count := tray.get_wild_count()
	return ScoreManager.preview_score(values, artifact_manager, wild_count)


func can_discard() -> bool:
	return discards_remaining > 0 and tray.selected_count() > 0


func can_reroll() -> bool:
	return rerolls_remaining > 0 and tray.selected_count() == 1


func can_score() -> bool:
	return hands_remaining > 0 and tray.count() == Tray.MAX_DICE


func is_game_over() -> bool:
	return current_state == GameState.GAME_OVER


func did_win() -> bool:
	return current_round > TOTAL_ROUNDS


func spend_coins(amount: int) -> bool:
	if coins < amount:
		return false
	coins -= amount
	coins_changed.emit(coins)
	return true


func add_unique_die_to_bag(die_data: UniqueDieData) -> void:
	# Add unique die to the dice resources and bag
	bag.append(die_data)
	_shuffle_bag()
