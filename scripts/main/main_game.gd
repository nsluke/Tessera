extends Node2D
## Main game scene - coordinates all game components

@onready var tray: Tray = $TrayContainer/Tray
@onready var hud: HUD = $CanvasLayer/HUD
@onready var game_manager: GameManager = $GameManager
@onready var artifact_manager: ArtifactManager = $ArtifactManager
@onready var shop: Shop = $CanvasLayer/Shop
@onready var scoring_display: ScoringDisplay = $CanvasLayer/ScoringDisplay
@onready var screen_effects: ScreenEffects = $ScreenEffects
@onready var bag_popup: BagPopup = $CanvasLayer/BagPopup
@onready var yahtzee_selector: YahtzeeCategorySelector = $YahtzeeCategorySelector

# Store dice references for scoring animation
var _scoring_dice: Array[Die] = []


func _ready() -> void:
	_setup_connections()
	game_manager.initialize(tray, artifact_manager)


func _setup_connections() -> void:
	# HUD button connections
	hud.discard_pressed.connect(_on_discard_pressed)
	hud.reroll_pressed.connect(_on_reroll_pressed)
	hud.score_pressed.connect(_on_score_pressed)
	hud.sort_pressed.connect(_on_sort_pressed)
	hud.bag_pressed.connect(_on_bag_pressed)

	# Tray connections
	tray.selection_changed.connect(_on_selection_changed)

	# Setup HUD with game manager and artifact manager
	hud.setup(game_manager)
	hud.setup_artifact_manager(artifact_manager)

	# Shop connections
	game_manager.shop_opened.connect(_on_shop_opened)
	shop.item_purchased.connect(_on_shop_item_purchased)
	shop.shop_closed.connect(_on_shop_closed)

	# Artifact manager connections
	artifact_manager.unique_die_acquired.connect(_on_unique_die_acquired)

	# Scoring display connections
	scoring_display.animation_completed.connect(_on_scoring_animation_completed)

	# Yahtzee category selector connections
	game_manager.category_selection_requested.connect(_on_category_selection_requested)
	yahtzee_selector.category_selected.connect(_on_yahtzee_category_selected)


func _on_discard_pressed() -> void:
	if game_manager.action_discard():
		_update_preview()
		tray.deselect_all()


func _on_reroll_pressed() -> void:
	if game_manager.action_reroll():
		_update_preview()


func _on_score_pressed() -> void:
	# Get result first to validate we can score
	var result := game_manager.action_score_no_remove()

	# In Yahtzee mode, result is empty until category is selected
	if game_manager.is_yahtzee_mode:
		# Dice stay in tray, selector will open via signal
		hud.update_button_states()
		return

	if result.is_empty():
		return

	_play_scoring_animation(result)


func _play_scoring_animation(result: Dictionary) -> void:
	# Release dice from tray for animation (disconnects signals, clears tracking)
	_scoring_dice = tray.release_dice_for_animation()

	# Reparent dice to main scene to preserve them during animation
	for die in _scoring_dice:
		var global_pos := die.global_position
		tray.remove_child(die)
		add_child(die)
		die.global_position = global_pos

	# Play screen effects based on score
	screen_effects.score_effect(result["score"] as int)

	# Play the animated scoring sequence
	scoring_display.play_scoring_sequence(result, _scoring_dice)

	# Disable buttons during animation
	hud.update_button_states()


func _on_sort_pressed() -> void:
	tray.sort_by_value()
	_update_preview()


func _on_selection_changed(_selected_dice: Array[Die]) -> void:
	hud.update_button_states()
	_update_preview()


func _update_preview() -> void:
	var preview := game_manager.get_score_preview()
	hud.update_preview(preview)

	# Highlight lowest die
	tray.clear_highlights()
	tray.highlight_lowest()

	# Update hand name in preview
	if not tray.get_values().is_empty():
		var wild_count := tray.get_wild_count()
		var result := ScoreManager.calculate_score(tray.get_values(), artifact_manager, wild_count)
		hud.update_hand_name(result["hand_name"])


func _on_shop_opened(coins: int, round_num: int, subround_num: int) -> void:
	var shop_items := artifact_manager.generate_shop_items(5)
	shop.open(coins, shop_items, round_num, subround_num)


func _on_shop_item_purchased(artifact: ArtifactData) -> void:
	# Spend coins
	game_manager.spend_coins(artifact.cost)

	# Acquire the artifact
	artifact_manager.acquire_artifact(artifact)

	# Update shop with new coin amount
	shop.update_coins(game_manager.coins)


func _on_shop_closed() -> void:
	game_manager.continue_from_shop()


func _on_unique_die_acquired(die_data: UniqueDieData) -> void:
	# Add the unique die to the game's bag
	game_manager.add_unique_die_to_bag(die_data)


func _on_scoring_animation_completed() -> void:
	# Clean up the animated dice
	for die in _scoring_dice:
		die.queue_free()
	_scoring_dice.clear()

	# Now let game manager continue with round logic
	game_manager.finish_scoring()


func _on_bag_pressed() -> void:
	bag_popup.open(game_manager.bag, game_manager.graveyard)


func _on_category_selection_requested(potential_scores: Dictionary, scorecard: YahtzeeScorecard) -> void:
	yahtzee_selector.open(potential_scores, scorecard)


func _on_yahtzee_category_selected(category: YahtzeeScorecard.Category) -> void:
	var result := game_manager.select_yahtzee_category(category)
	if result.is_empty():
		return

	_play_scoring_animation(result)
