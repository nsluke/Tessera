extends Control
## Main scene controller for Vulcan game mode

@onready var vulcan_manager: VulcanManager = $VulcanManager
@onready var vulcan_tray: VulcanTray = $CenterContainer/VulcanTray
@onready var vulcan_hud: VulcanHUD = $VulcanHUD
@onready var vulcan_shop: VulcanShop = $VulcanShop

var _has_rolled: bool = false


func _ready() -> void:
	# Connect HUD signals
	vulcan_hud.roll_pressed.connect(_on_roll_pressed)
	vulcan_hud.score_pressed.connect(_on_score_pressed)
	vulcan_hud.shop_pressed.connect(_on_shop_pressed)
	vulcan_hud.retry_pressed.connect(_on_retry_pressed)
	vulcan_hud.menu_pressed.connect(_on_menu_pressed)

	# Connect manager signals
	vulcan_manager.resources_changed.connect(_on_resources_changed)
	vulcan_manager.hands_changed.connect(_on_hands_changed)
	vulcan_manager.round_changed.connect(_on_round_changed)
	vulcan_manager.target_changed.connect(_on_target_changed)
	vulcan_manager.roll_complete.connect(_on_roll_complete)
	vulcan_manager.tray_changed.connect(_on_tray_changed)
	vulcan_manager.game_over.connect(_on_game_over)

	# Connect shop signals
	vulcan_shop.shop_closed.connect(_on_shop_closed)
	vulcan_shop.upgrade_applied.connect(_on_upgrade_applied)

	# Initialize game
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

	vulcan_manager.initialize(bag)

	# Setup tray with current dice in tray
	vulcan_tray.setup(vulcan_manager.get_tray())

	# Setup HUD
	vulcan_hud.setup(vulcan_manager.get_resource_pool())

	# Setup shop
	vulcan_shop.setup(vulcan_manager)

	_update_button_states()


func _on_roll_pressed() -> void:
	if not vulcan_manager.can_roll():
		return

	# Roll dice visually through tray
	var faces := vulcan_tray.roll_all(vulcan_manager.rng)

	# Also roll in manager (to keep state in sync)
	vulcan_manager.roll_dice()

	_has_rolled = true
	_update_button_states()


func _on_score_pressed() -> void:
	if not _has_rolled:
		return

	vulcan_manager.score_roll()
	_has_rolled = false
	# Tray refresh handled by tray_changed signal
	_update_button_states()


func _on_shop_pressed() -> void:
	vulcan_shop.open()


func _on_shop_closed() -> void:
	# Shop closed, continue playing
	pass


func _on_upgrade_applied() -> void:
	# Refresh tray with current tray dice (upgrades persist on the same dice objects)
	vulcan_tray.setup(vulcan_manager.get_tray())
	vulcan_hud.update_resources()


func _on_resources_changed(pool: ResourcePool) -> void:
	vulcan_hud.update_resources()


func _on_hands_changed(remaining: int, total: int) -> void:
	vulcan_hud.update_hands(remaining, total)


func _on_round_changed(round_num: int, subround_num: int) -> void:
	vulcan_hud.update_round(round_num, subround_num)


func _on_target_changed(target: int) -> void:
	vulcan_hud.update_target(target)


func _on_roll_complete(faces: Array[DieFace]) -> void:
	# Faces are already shown via vulcan_tray.roll_all()
	pass


func _on_tray_changed(tray_dice: Array[VulcanDieData]) -> void:
	vulcan_tray.setup(tray_dice)


func _on_game_over(won: bool) -> void:
	var pool := vulcan_manager.get_resource_pool()
	var target := vulcan_manager.get_target()
	vulcan_hud.show_game_over(won, pool.pentacles, target)


func _update_button_states() -> void:
	vulcan_hud.set_roll_enabled(vulcan_manager.can_roll() and not _has_rolled)
	vulcan_hud.set_score_enabled(_has_rolled and not vulcan_manager.is_game_over())


func _on_retry_pressed() -> void:
	# Restart the game
	get_tree().reload_current_scene()


func _on_menu_pressed() -> void:
	# Return to bag selection
	get_tree().change_scene_to_file("res://scenes/main/bag_selection.tscn")
