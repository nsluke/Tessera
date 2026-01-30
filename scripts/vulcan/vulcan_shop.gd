class_name VulcanShop
extends CanvasLayer
## Shop UI for Vulcan mode - shows exploded dice views for upgrading faces

signal shop_closed
signal upgrade_applied

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/VBox/TitleLabel
@onready var resources_label: Label = $Panel/VBox/ResourcesLabel
@onready var dice_scroll: ScrollContainer = $Panel/VBox/DiceScroll
@onready var dice_container: HBoxContainer = $Panel/VBox/DiceScroll/DiceContainer
@onready var upgrade_panel: PanelContainer = $Panel/VBox/UpgradePanel
@onready var upgrade_info_label: Label = $Panel/VBox/UpgradePanel/VBox/InfoLabel
@onready var change_type_container: HBoxContainer = $Panel/VBox/UpgradePanel/VBox/ChangeTypeContainer
@onready var increase_value_button: Button = $Panel/VBox/UpgradePanel/VBox/IncreaseValueButton
@onready var buy_die_button: Button = $Panel/VBox/BuyDieButton
@onready var close_button: Button = $Panel/VBox/CloseButton

var _dice_views: Array[DieExplodedView] = []
var _selected_die_index: int = -1
var _selected_face_index: int = -1

# Upgrade costs
const CHANGE_TYPE_COST: int = 3  # Diamonds
const INCREASE_VALUE_COST: int = 2  # Same resource type
const NEW_DIE_COST: Dictionary = {
	BagData.ResourceType.DIAMONDS: 5,
	BagData.ResourceType.LEAVES: 5,
	BagData.ResourceType.COINS: 5
}


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	buy_die_button.pressed.connect(_on_buy_die_pressed)
	increase_value_button.pressed.connect(_on_increase_value_pressed)
	visible = false


func setup(_manager = null) -> void:
	pass


func open() -> void:
	if not VulcanManager.is_run_active:
		return

	_selected_die_index = -1
	_selected_face_index = -1
	_refresh_display()
	visible = true


func close() -> void:
	visible = false
	shop_closed.emit()


func _refresh_display() -> void:
	_update_resources_display()
	_populate_dice_views()
	_update_buy_button()
	_update_upgrade_panel()


func _update_resources_display() -> void:
	var pool := VulcanManager.get_resource_pool()
	resources_label.text = "⭐ %d  💎 %d  🍃 %d  💵 %d" % [
		pool.pentacles,
		pool.diamonds,
		pool.leaves,
		pool.coins
	]


func _populate_dice_views() -> void:
	# Clear existing
	for view in _dice_views:
		view.queue_free()
	_dice_views.clear()

	var dice := VulcanManager.get_dice()
	for i in range(dice.size()):
		var view := DieExplodedView.new()
		dice_container.add_child(view)
		view.setup(dice[i], i)
		view.face_selected.connect(_on_face_selected)
		_dice_views.append(view)


func _update_buy_button() -> void:
	var pool := VulcanManager.get_resource_pool()
	var can_afford := pool.can_afford_cost(NEW_DIE_COST)
	buy_die_button.disabled = not can_afford

	var cost_text := "💎%d 🍃%d 💵%d" % [
		NEW_DIE_COST[BagData.ResourceType.DIAMONDS],
		NEW_DIE_COST[BagData.ResourceType.LEAVES],
		NEW_DIE_COST[BagData.ResourceType.COINS]
	]
	buy_die_button.text = "Buy New Die (%s)" % cost_text


func _update_upgrade_panel() -> void:
	if _selected_die_index < 0 or _selected_face_index < 0:
		upgrade_panel.visible = false
		return

	upgrade_panel.visible = true

	var dice := VulcanManager.get_dice()
	if _selected_die_index >= dice.size():
		upgrade_panel.visible = false
		return

	var die := dice[_selected_die_index]
	if _selected_face_index >= die.faces.size():
		upgrade_panel.visible = false
		return

	var face := die.faces[_selected_face_index]
	var pool := VulcanManager.get_resource_pool()

	# Update info label
	upgrade_info_label.text = "Die %d, Face: %s %d" % [
		_selected_die_index + 1,
		face.get_resource_icon(),
		face.value
	]

	# Update change type buttons
	_update_type_buttons(pool)

	# Update increase value button
	var can_increase := pool.can_afford(face.resource_type, INCREASE_VALUE_COST)
	increase_value_button.disabled = not can_increase
	increase_value_button.text = "+1 Value (%s %d)" % [face.get_resource_icon(), INCREASE_VALUE_COST]


func _update_type_buttons(pool: ResourcePool) -> void:
	# Clear existing type buttons
	for child in change_type_container.get_children():
		child.queue_free()

	var can_afford := pool.can_afford(BagData.ResourceType.DIAMONDS, CHANGE_TYPE_COST)

	# Add label
	var label := Label.new()
	label.text = "Change to (💎%d):" % CHANGE_TYPE_COST
	change_type_container.add_child(label)

	# Add type buttons
	var types := [
		BagData.ResourceType.PENTACLES,
		BagData.ResourceType.DIAMONDS,
		BagData.ResourceType.LEAVES,
		BagData.ResourceType.COINS
	]

	for type in types:
		var btn := Button.new()
		btn.text = _get_type_icon(type)
		btn.custom_minimum_size = Vector2(45, 40)
		btn.disabled = not can_afford
		btn.pressed.connect(_on_type_selected.bind(type))
		change_type_container.add_child(btn)


func _on_face_selected(die_index: int, face_index: int) -> void:
	# Clear selection on other dice
	for i in range(_dice_views.size()):
		if i != die_index:
			_dice_views[i].clear_selection()

	_selected_die_index = die_index
	_selected_face_index = face_index
	_update_upgrade_panel()


func _on_type_selected(new_type: BagData.ResourceType) -> void:
	if _selected_die_index < 0 or _selected_face_index < 0:
		return

	var dice := VulcanManager.get_dice()
	if _selected_die_index >= dice.size():
		return

	var current_face := dice[_selected_die_index].faces[_selected_face_index]
	if current_face.resource_type == new_type:
		return  # Already this type

	var cost := {BagData.ResourceType.DIAMONDS: CHANGE_TYPE_COST}
	if VulcanManager.upgrade_face_type(_selected_die_index, _selected_face_index, new_type, cost):
		_refresh_after_upgrade()


func _on_increase_value_pressed() -> void:
	if _selected_die_index < 0 or _selected_face_index < 0:
		return

	var dice := VulcanManager.get_dice()
	if _selected_die_index >= dice.size():
		return

	var face := dice[_selected_die_index].faces[_selected_face_index]
	var cost := {face.resource_type: INCREASE_VALUE_COST}

	if VulcanManager.upgrade_face_value(_selected_die_index, _selected_face_index, cost):
		_refresh_after_upgrade()


func _refresh_after_upgrade() -> void:
	_refresh_display()

	# Re-select the same face
	if _selected_die_index >= 0 and _selected_die_index < _dice_views.size():
		_dice_views[_selected_die_index].refresh()
		if _selected_face_index >= 0:
			_update_upgrade_panel()

	upgrade_applied.emit()


func _on_buy_die_pressed() -> void:
	if VulcanManager.buy_new_die(NEW_DIE_COST):
		_refresh_display()
		upgrade_applied.emit()


func _on_close_pressed() -> void:
	close()


func _get_type_icon(type: BagData.ResourceType) -> String:
	match type:
		BagData.ResourceType.PENTACLES:
			return "⭐"
		BagData.ResourceType.DIAMONDS:
			return "💎"
		BagData.ResourceType.LEAVES:
			return "🍃"
		BagData.ResourceType.COINS:
			return "💵"
		_:
			return "?"
