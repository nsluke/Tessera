extends Control
## Main scene controller for Vulcan game mode
## This scene connects UI components to the VulcanManager singleton.
## All game logic lives in VulcanManager - this scene only handles display.

@onready var vulcan_tray = $CenterContainer/VulcanTray
@onready var vulcan_hud = $VulcanHUD
@onready var vulcan_shop = $VulcanShop
@onready var vulcan_options = $VulcanOptions

# Track if tray needs refresh before next roll (deferred setup)
var _tray_needs_refresh: bool = false


func _ready() -> void:
	# Connect HUD button signals
	vulcan_hud.roll_pressed.connect(_on_roll_pressed)
	vulcan_hud.shop_pressed.connect(_on_shop_pressed)
	vulcan_hud.options_pressed.connect(_on_options_pressed)
	vulcan_hud.retry_pressed.connect(_on_retry_pressed)
	vulcan_hud.menu_pressed.connect(_on_menu_pressed)

	# Connect tray signals for auto-scoring
	vulcan_tray.all_dice_landed.connect(_on_all_dice_landed)

	# Connect VulcanManager signals (singleton)
	VulcanManager.resources_changed.connect(_on_resources_changed)
	VulcanManager.hands_changed.connect(_on_hands_changed)
	VulcanManager.round_changed.connect(_on_round_changed)
	VulcanManager.target_changed.connect(_on_target_changed)
	VulcanManager.roll_complete.connect(_on_roll_complete)
	VulcanManager.tray_changed.connect(_on_tray_changed)
	VulcanManager.state_changed.connect(_on_state_changed)
	VulcanManager.game_over.connect(_on_game_over)

	# Connect shop signals
	vulcan_shop.shop_closed.connect(_on_shop_closed)
	vulcan_shop.upgrade_applied.connect(_on_upgrade_applied)

	# Start the game
	_start_game()


func _start_game() -> void:
	var bag := GameConfig.selected_bag
	if not bag:
		# Fallback: create default Vulcan bag for testing
		bag = BagData.new()
		bag.game_mode = BagData.GameMode.VULCAN
		bag.mode_config = {
			"starting_target": 5,
			"target_increment": 3
		}

	# Start the run in the singleton
	VulcanManager.start_run(bag)

	# Setup UI components
	vulcan_tray.setup(VulcanManager.get_tray())
	vulcan_hud.setup(VulcanManager.get_resource_pool())
	vulcan_shop.setup(VulcanManager)
	vulcan_options.setup(VulcanManager)

	_update_button_states()


# --- Button Handlers (forward to VulcanManager) ---

func _on_roll_pressed() -> void:
	# Refresh tray visuals if dice changed since last roll
	if _tray_needs_refresh:
		vulcan_tray.setup(VulcanManager.get_tray())
		_tray_needs_refresh = false
	VulcanManager.roll_dice()


func _on_shop_pressed() -> void:
	vulcan_shop.open()


func _on_options_pressed() -> void:
	vulcan_options.open()


func _on_retry_pressed() -> void:
	# End current run and start fresh
	VulcanManager.end_run()
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	VulcanManager.end_run()
	get_tree().change_scene_to_file("res://scenes/main/bag_selection.tscn")


# --- VulcanManager Signal Handlers (update UI) ---

func _on_state_changed(_new_state: int) -> void:
	_update_button_states()


func _on_roll_complete(faces: Array[DieFace]) -> void:
	# Display the rolled faces with animation (auto-score happens when dice land)
	vulcan_tray.display_roll(faces)
	_update_button_states()


func _on_all_dice_landed() -> void:
	# Auto-score when all dice have finished their animation
	if VulcanManager.can_score():
		VulcanManager.score_roll()
		_update_button_states()


func _on_tray_changed(_tray_dice: Array[VulcanDieData]) -> void:
	# Mark tray for refresh on next roll (keeps current dice visible until then)
	_tray_needs_refresh = true


func _on_resources_changed(pool: ResourcePool) -> void:
	vulcan_hud.update_resources()


func _on_hands_changed(remaining: int, total: int) -> void:
	vulcan_hud.update_hands(remaining, total)


func _on_round_changed(round_num: int, subround_num: int) -> void:
	vulcan_hud.update_round(round_num, subround_num)


func _on_target_changed(target: int) -> void:
	vulcan_hud.update_target(target)


func _on_game_over(won: bool) -> void:
	var pool := VulcanManager.get_resource_pool()
	var target := VulcanManager.get_target()
	vulcan_hud.show_game_over(won, pool.pentacles, target)


# --- Shop Handlers ---

func _on_shop_closed() -> void:
	pass


func _on_upgrade_applied() -> void:
	# Immediately refresh tray when upgrades are applied in shop
	vulcan_tray.setup(VulcanManager.get_tray())
	_tray_needs_refresh = false
	vulcan_hud.update_resources()


# --- UI State ---

func _update_button_states() -> void:
	vulcan_hud.set_roll_enabled(VulcanManager.can_roll())
