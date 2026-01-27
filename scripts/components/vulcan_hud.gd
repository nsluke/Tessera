class_name VulcanHUD
extends Control
## HUD for Vulcan mode showing resources, target, and actions

signal roll_pressed
signal score_pressed
signal shop_pressed
signal retry_pressed
signal menu_pressed

@onready var pentacles_label: Label = $TopBar/PentaclesLabel
@onready var diamonds_label: Label = $TopBar/DiamondsLabel
@onready var leaves_label: Label = $TopBar/LeavesLabel
@onready var coins_label: Label = $TopBar/CoinsLabel

@onready var target_label: Label = $InfoBar/TargetLabel
@onready var hands_label: Label = $InfoBar/HandsLabel
@onready var round_label: Label = $InfoBar/RoundLabel

@onready var roll_button: Button = $ActionBar/RollButton
@onready var score_button: Button = $ActionBar/ScoreButton
@onready var shop_button: Button = $ActionBar/ShopButton
@onready var options_button: Button = $ActionBar/OptionsButton


@onready var game_over_overlay: ColorRect = $GameOverOverlay
@onready var game_over_title: Label = $GameOverOverlay/GameOverPanel/VBox/TitleLabel
@onready var game_over_score: Label = $GameOverOverlay/GameOverPanel/VBox/ScoreLabel
@onready var retry_button: Button = $GameOverOverlay/GameOverPanel/VBox/RetryButton
@onready var menu_button: Button = $GameOverOverlay/GameOverPanel/VBox/MenuButton

var resource_pool: ResourcePool = null

# Track previous values for animation
var _prev_pentacles: int = 0
var _prev_diamonds: int = 0
var _prev_leaves: int = 0
var _prev_coins: int = 0


func _ready() -> void:
	roll_button.pressed.connect(_on_roll_pressed)
	score_button.pressed.connect(_on_score_pressed)
	shop_button.pressed.connect(_on_shop_pressed)
	retry_button.pressed.connect(_on_retry_pressed)
	menu_button.pressed.connect(_on_menu_pressed)


func setup(pool: ResourcePool) -> void:
	resource_pool = pool
	# Reset tracking for animations
	_prev_pentacles = 0
	_prev_diamonds = 0
	_prev_leaves = 0
	_prev_coins = 0
	update_resources()


func update_resources() -> void:
	if not resource_pool:
		return

	# Check for changes and animate
	if resource_pool.pentacles > _prev_pentacles:
		_animate_resource_gain(pentacles_label, resource_pool.pentacles - _prev_pentacles)
	if resource_pool.diamonds > _prev_diamonds:
		_animate_resource_gain(diamonds_label, resource_pool.diamonds - _prev_diamonds)
	if resource_pool.leaves > _prev_leaves:
		_animate_resource_gain(leaves_label, resource_pool.leaves - _prev_leaves)
	if resource_pool.coins > _prev_coins:
		_animate_resource_gain(coins_label, resource_pool.coins - _prev_coins)

	# Update display
	pentacles_label.text = "⭐ %d" % resource_pool.pentacles
	diamonds_label.text = "💎 %d" % resource_pool.diamonds
	leaves_label.text = "🍃 %d" % resource_pool.leaves
	coins_label.text = "🪙 %d" % resource_pool.coins

	# Store for next comparison
	_prev_pentacles = resource_pool.pentacles
	_prev_diamonds = resource_pool.diamonds
	_prev_leaves = resource_pool.leaves
	_prev_coins = resource_pool.coins


func _animate_resource_gain(label: Label, amount: int) -> void:
	## Pulse animation when resources are gained
	var tween := create_tween()
	tween.set_parallel(true)

	# Scale up and change color
	tween.tween_property(label, "scale", Vector2(1.3, 1.3), 0.1).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(label, "modulate", Color(1.5, 1.5, 0.5), 0.1)

	# Return to normal
	tween.chain().tween_property(label, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BOUNCE)
	tween.parallel().tween_property(label, "modulate", Color.WHITE, 0.2)

	# Set pivot to center for proper scaling
	label.pivot_offset = label.size / 2


func update_target(target: int) -> void:
	target_label.text = "Target: %d ⭐" % target


func update_hands(remaining: int, total: int) -> void:
	hands_label.text = "Hands: %d/%d" % [remaining, total]


func update_round(round_num: int, subround_num: int) -> void:
	round_label.text = "Round %d-%d" % [round_num, subround_num]


func set_roll_enabled(enabled: bool) -> void:
	roll_button.disabled = not enabled


func set_score_enabled(enabled: bool) -> void:
	score_button.disabled = not enabled


func show_result(pentacles_gained: int, total_pentacles: int, target: int) -> void:
	var result_text := "+%d ⭐ (%d/%d)" % [pentacles_gained, total_pentacles, target]
	# Could show a popup or animate the pentacles counter
	update_resources()


func show_game_over(won: bool, final_pentacles: int, target: int) -> void:
	if won:
		game_over_title.text = "Victory!"
		game_over_score.text = "You collected %d pentacles!" % final_pentacles
	else:
		game_over_title.text = "Game Over"
		game_over_score.text = "%d/%d pentacles" % [final_pentacles, target]

	game_over_overlay.visible = true
	roll_button.disabled = true
	score_button.disabled = true
	shop_button.disabled = true


func _on_roll_pressed() -> void:
	roll_pressed.emit()


func _on_score_pressed() -> void:
	score_pressed.emit()


func _on_shop_pressed() -> void:
	shop_pressed.emit()


func _on_retry_pressed() -> void:
	retry_pressed.emit()


func _on_menu_pressed() -> void:
	menu_pressed.emit()
