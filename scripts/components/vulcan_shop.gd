class_name VulcanShop
extends CanvasLayer
## Shop UI for Vulcan mode - upgrade dice faces and buy new dice

signal shop_closed
signal upgrade_applied

const FACE_UPGRADE_PANEL_SCENE = preload("res://scenes/components/face_upgrade_panel.tscn")

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var resources_label: Label = $Panel/VBox/ResourcesLabel
@onready var dice_container: HBoxContainer = $Panel/VBox/DiceContainer
@onready var buy_die_button: Button = $Panel/VBox/BuyDieButton
@onready var close_button: Button = $Panel/VBox/CloseButton
@onready var upgrade_panel_container: Control = $UpgradePanelContainer

var vulcan_manager: VulcanManager = null
var resource_pool: ResourcePool = null
var _dice_buttons: Array[Button] = []
var _current_upgrade_panel: FaceUpgradePanel = null

# Cost to buy a new die (TBD through playtesting)
const NEW_DIE_COST: Dictionary = {
	BagData.ResourceType.DIAMONDS: 5,
	BagData.ResourceType.LEAVES: 5,
	BagData.ResourceType.COINS: 5
}


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	buy_die_button.pressed.connect(_on_buy_die_pressed)
	visible = false


func setup(manager: VulcanManager) -> void:
	vulcan_manager = manager
	resource_pool = manager.get_resource_pool()


func open() -> void:
	if not vulcan_manager:
		return

	_refresh_display()
	visible = true


func close() -> void:
	_close_upgrade_panel()
	visible = false
	shop_closed.emit()


func _refresh_display() -> void:
	_update_resources_display()
	_populate_dice()
	_update_buy_button()


func _update_resources_display() -> void:
	if not resource_pool:
		return

	resources_label.text = "⭐ %d  💎 %d  🍃 %d  🪙 %d" % [
		resource_pool.pentacles,
		resource_pool.diamonds,
		resource_pool.leaves,
		resource_pool.coins
	]


func _populate_dice() -> void:
	# Clear existing
	for btn in _dice_buttons:
		btn.queue_free()
	_dice_buttons.clear()

	if not vulcan_manager:
		return

	var dice := vulcan_manager.get_dice()
	for i in range(dice.size()):
		var die := dice[i]
		var btn := Button.new()
		btn.text = "Die %d\n%s" % [i + 1, _get_die_summary(die)]
		btn.custom_minimum_size = Vector2(100, 80)
		btn.pressed.connect(_on_die_selected.bind(i))
		dice_container.add_child(btn)
		_dice_buttons.append(btn)


func _get_die_summary(die: VulcanDieData) -> String:
	# Count faces by type
	var counts := {}
	for face in die.faces:
		var icon := face.get_resource_icon()
		counts[icon] = counts.get(icon, 0) + 1

	var parts: Array[String] = []
	for icon in counts:
		parts.append("%d%s" % [counts[icon], icon])
	return " ".join(parts)


func _update_buy_button() -> void:
	var can_afford := resource_pool.can_afford_cost(NEW_DIE_COST)
	buy_die_button.disabled = not can_afford

	var cost_text := "💎%d 🍃%d 🪙%d" % [
		NEW_DIE_COST[BagData.ResourceType.DIAMONDS],
		NEW_DIE_COST[BagData.ResourceType.LEAVES],
		NEW_DIE_COST[BagData.ResourceType.COINS]
	]
	buy_die_button.text = "Buy New Die (%s)" % cost_text


func _on_die_selected(die_index: int) -> void:
	_close_upgrade_panel()

	var dice := vulcan_manager.get_dice()
	if die_index < 0 or die_index >= dice.size():
		return

	# Open upgrade panel for this die
	_current_upgrade_panel = FACE_UPGRADE_PANEL_SCENE.instantiate()
	upgrade_panel_container.add_child(_current_upgrade_panel)
	_current_upgrade_panel.setup(dice[die_index], die_index, resource_pool)
	_current_upgrade_panel.upgrade_requested.connect(_on_upgrade_requested)
	_current_upgrade_panel.closed.connect(_close_upgrade_panel)


func _on_upgrade_requested(die_index: int, face_index: int, upgrade_type: String, new_type: BagData.ResourceType) -> void:
	var success := false

	if upgrade_type == "change_type":
		var cost := {BagData.ResourceType.DIAMONDS: FaceUpgradePanel.CHANGE_TYPE_COST}
		success = vulcan_manager.upgrade_face_type(die_index, face_index, new_type, cost)
	elif upgrade_type == "increase_value":
		var face := vulcan_manager.get_dice()[die_index].faces[face_index]
		var cost := {face.resource_type: FaceUpgradePanel.INCREASE_VALUE_COST}
		success = vulcan_manager.upgrade_face_value(die_index, face_index, cost)

	if success:
		_refresh_display()
		if _current_upgrade_panel:
			_current_upgrade_panel.refresh_after_upgrade()
		upgrade_applied.emit()


func _on_buy_die_pressed() -> void:
	if vulcan_manager.buy_new_die(NEW_DIE_COST):
		_refresh_display()
		upgrade_applied.emit()


func _close_upgrade_panel() -> void:
	if _current_upgrade_panel:
		_current_upgrade_panel.queue_free()
		_current_upgrade_panel = null


func _on_close_pressed() -> void:
	close()
