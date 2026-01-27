class_name HUD
extends Control
## Heads-up display showing game state, resources, and action buttons

signal discard_pressed
signal reroll_pressed
signal score_pressed
signal sort_pressed
signal bag_pressed

@onready var round_label: Label = $TopBar/RoundLabel
@onready var score_label: Label = $TopBar/ScoreLabel
@onready var target_label: Label = $TopBar/TargetLabel
@onready var coins_label: Label = $TopBar/CoinsLabel

@onready var hands_label: Label = $ResourceBar/HandsLabel
@onready var discards_label: Label = $ResourceBar/DiscardsLabel
@onready var rerolls_label: Label = $ResourceBar/RerollsLabel

@onready var discard_button: Button = $ActionBar/DiscardButton
@onready var reroll_button: Button = $ActionBar/RerollButton
@onready var score_button: Button = $ActionBar/ScoreButton
@onready var sort_button: Button = $ActionBar/SortButton
@onready var bag_button: Button = $ActionBar/BagButton
@onready var menu_button: Button = $ActionBar/MenuButton

@onready var preview_label: Label = $PreviewPanel/VBox/PreviewLabel
@onready var hand_name_label: Label = $PreviewPanel/VBox/HandNameLabel

@onready var inventory_panel: PanelContainer = $InventoryPanel
@onready var inventory_container: GridContainer = $InventoryPanel/VBox/ScrollContainer/InventoryGrid
@onready var inventory_label: Label = $InventoryPanel/VBox/InventoryLabel
@onready var artifact_detail_panel: PanelContainer = $ArtifactDetailPanel
@onready var artifact_detail_name: Label = $ArtifactDetailPanel/VBox/ArtifactDetailName
@onready var artifact_detail_desc: Label = $ArtifactDetailPanel/VBox/ArtifactDetailDesc
@onready var artifact_detail_close: Button = $ArtifactDetailPanel/VBox/CloseButton

const ARTIFACT_ICON_SCENE = preload("res://scenes/components/artifact_icon.tscn")

var game_manager: GameManager
var artifact_manager: ArtifactManager


func _ready() -> void:
	discard_button.pressed.connect(_on_discard_pressed)
	reroll_button.pressed.connect(_on_reroll_pressed)
	score_button.pressed.connect(_on_score_pressed)
	sort_button.pressed.connect(_on_sort_pressed)
	bag_button.pressed.connect(_on_bag_pressed)
	artifact_detail_close.pressed.connect(_hide_artifact_detail)
	artifact_detail_panel.visible = false


func setup(manager: GameManager) -> void:
	game_manager = manager
	manager.resources_changed.connect(_on_resources_changed)
	manager.score_changed.connect(_on_score_changed)
	manager.round_changed.connect(_on_round_changed)
	manager.state_changed.connect(_on_state_changed)
	manager.coins_changed.connect(_on_coins_changed)
	_update_bag_button()


func setup_artifact_manager(manager: ArtifactManager) -> void:
	artifact_manager = manager
	manager.artifact_acquired.connect(_on_artifact_acquired)
	_update_inventory_label()


func _on_artifact_acquired(artifact: ArtifactData) -> void:
	add_artifact_to_inventory(artifact)


func add_artifact_to_inventory(artifact: ArtifactData) -> void:
	var icon = ARTIFACT_ICON_SCENE.instantiate() as ArtifactIcon
	inventory_container.add_child(icon)
	icon.setup(artifact)
	icon.clicked.connect(_on_artifact_clicked)
	_update_inventory_label()
	_play_artifact_added_animation(icon)


func _update_inventory_label() -> void:
	var count := inventory_container.get_child_count()
	inventory_label.text = "Artifacts (%d)" % count


func _play_artifact_added_animation(icon: ArtifactIcon) -> void:
	icon.scale = Vector2(0.5, 0.5)
	icon.modulate.a = 0

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(icon, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(icon, "modulate:a", 1.0, 0.2)


func update_preview(preview_text: String) -> void:
	if preview_label:
		preview_label.text = preview_text


func update_hand_name(hand_name: String) -> void:
	if hand_name_label:
		hand_name_label.text = hand_name


func update_button_states() -> void:
	if not game_manager:
		return

	discard_button.disabled = not game_manager.can_discard()
	reroll_button.disabled = not game_manager.can_reroll()
	score_button.disabled = not game_manager.can_score()


func show_result(result: Dictionary) -> void:
	var text := "%s!\n+%d points" % [result["hand_name"], result["score"]]
	update_preview(text)


func show_game_over(won: bool) -> void:
	if won:
		update_preview("Victory!\nYou completed all rounds!")
	else:
		update_preview("Game Over\nBetter luck next time!")

	discard_button.disabled = true
	reroll_button.disabled = true
	score_button.disabled = true


func _on_resources_changed(hands: int, discards: int, rerolls: int) -> void:
	hands_label.text = "Hands: %d" % hands
	discards_label.text = "Discards: %d" % discards
	rerolls_label.text = "Rerolls: %d" % rerolls
	update_button_states()


func _on_score_changed(round_score: int, target_score: int) -> void:
	score_label.text = "Score: %d" % round_score
	target_label.text = "Target: %d" % target_score


func _on_round_changed(round_num: int, subround_num: int) -> void:
	round_label.text = "Round %d-%d" % [round_num, subround_num]


func _on_coins_changed(new_amount: int) -> void:
	coins_label.text = "Coins: %d" % new_amount


func _on_state_changed(new_state: GameManager.GameState) -> void:
	update_button_states()
	_update_bag_button()

	if new_state == GameManager.GameState.GAME_OVER:
		show_game_over(game_manager.did_win())


func _update_bag_button() -> void:
	if not game_manager or not game_manager.tray:
		return
	var in_bag := game_manager.bag.size()
	var total := in_bag + game_manager.graveyard.size() + game_manager.tray.count()
	bag_button.text = "View Bag: %d/%d" % [in_bag, total]


func _on_discard_pressed() -> void:
	discard_pressed.emit()


func _on_reroll_pressed() -> void:
	reroll_pressed.emit()


func _on_score_pressed() -> void:
	score_pressed.emit()


func _on_sort_pressed() -> void:
	sort_pressed.emit()


func _on_bag_pressed() -> void:
	bag_pressed.emit()

func _on_menu_pressed() -> void:
	menu_pressed.emit()


func _on_artifact_clicked(artifact: ArtifactData) -> void:
	_show_artifact_detail(artifact)


func _show_artifact_detail(artifact: ArtifactData) -> void:
	artifact_detail_name.text = artifact.name
	artifact_detail_desc.text = artifact.description
	artifact_detail_panel.visible = true


func _hide_artifact_detail() -> void:
	artifact_detail_panel.visible = false
