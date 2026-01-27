class_name FaceUpgradePanel
extends PanelContainer
## Shows a single die's 6 faces and allows upgrading them

signal upgrade_requested(die_index: int, face_index: int, upgrade_type: String, new_type: BagData.ResourceType)
signal closed

@onready var title_label: Label = $VBox/TitleLabel
@onready var faces_grid: GridContainer = $VBox/FacesGrid
@onready var upgrade_options: VBoxContainer = $VBox/UpgradeOptions
@onready var change_type_button: Button = $VBox/UpgradeOptions/ChangeTypeButton
@onready var increase_value_button: Button = $VBox/UpgradeOptions/IncreaseValueButton
@onready var type_selector: HBoxContainer = $VBox/UpgradeOptions/TypeSelector
@onready var close_button: Button = $VBox/CloseButton
@onready var cost_label: Label = $VBox/UpgradeOptions/CostLabel

var die_data: VulcanDieData = null
var die_index: int = -1
var selected_face_index: int = -1
var resource_pool: ResourcePool = null

var _face_buttons: Array[Button] = []

# Upgrade costs (TBD through playtesting)
const CHANGE_TYPE_COST: int = 3  # Cost in diamonds/leaves/coins
const INCREASE_VALUE_COST: int = 2  # Cost in same resource type


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	change_type_button.pressed.connect(_on_change_type_pressed)
	increase_value_button.pressed.connect(_on_increase_value_pressed)

	# Create type selector buttons
	_setup_type_selector()

	upgrade_options.visible = false
	type_selector.visible = false


func _setup_type_selector() -> void:
	# Clear existing children
	for child in type_selector.get_children():
		child.queue_free()

	# Add a button for each resource type
	for type in [BagData.ResourceType.PENTACLES, BagData.ResourceType.DIAMONDS,
				 BagData.ResourceType.LEAVES, BagData.ResourceType.COINS]:
		var btn := Button.new()
		btn.text = _get_type_icon(type)
		btn.custom_minimum_size = Vector2(50, 40)
		btn.pressed.connect(_on_type_selected.bind(type))
		type_selector.add_child(btn)


func setup(die: VulcanDieData, index: int, pool: ResourcePool) -> void:
	die_data = die
	die_index = index
	resource_pool = pool
	selected_face_index = -1

	title_label.text = "Die %d - Select a face to upgrade" % (index + 1)

	_populate_faces()
	upgrade_options.visible = false
	type_selector.visible = false


func _populate_faces() -> void:
	# Clear existing face buttons
	for btn in _face_buttons:
		btn.queue_free()
	_face_buttons.clear()

	if not die_data:
		return

	for i in range(die_data.faces.size()):
		var face := die_data.faces[i]
		var btn := Button.new()
		btn.text = "%s %d" % [face.get_resource_icon(), face.value]
		btn.custom_minimum_size = Vector2(70, 60)
		btn.pressed.connect(_on_face_selected.bind(i))
		faces_grid.add_child(btn)
		_face_buttons.append(btn)


func _on_face_selected(face_index: int) -> void:
	selected_face_index = face_index

	# Highlight selected face
	for i in range(_face_buttons.size()):
		if i == face_index:
			_face_buttons[i].modulate = Color(1.2, 1.2, 0.8)
		else:
			_face_buttons[i].modulate = Color.WHITE

	# Show upgrade options
	upgrade_options.visible = true
	type_selector.visible = false

	var face := die_data.faces[face_index]
	title_label.text = "Die %d, Face %d: %s" % [die_index + 1, face_index + 1, face.get_display_text()]

	_update_upgrade_buttons()


func _update_upgrade_buttons() -> void:
	if selected_face_index < 0 or not die_data:
		return

	var face := die_data.faces[selected_face_index]

	# Check if can afford change type (costs diamonds)
	var can_change := resource_pool.can_afford(BagData.ResourceType.DIAMONDS, CHANGE_TYPE_COST)
	change_type_button.disabled = not can_change
	change_type_button.text = "Change Type (💎 %d)" % CHANGE_TYPE_COST

	# Check if can afford increase value (costs same resource type)
	var can_increase := resource_pool.can_afford(face.resource_type, INCREASE_VALUE_COST)
	increase_value_button.disabled = not can_increase
	increase_value_button.text = "Increase Value (%s %d)" % [face.get_resource_icon(), INCREASE_VALUE_COST]

	cost_label.text = ""


func _on_change_type_pressed() -> void:
	# Show type selector
	type_selector.visible = true
	cost_label.text = "Select new resource type (costs 💎 %d)" % CHANGE_TYPE_COST


func _on_type_selected(new_type: BagData.ResourceType) -> void:
	if selected_face_index < 0:
		return

	var current_face := die_data.faces[selected_face_index]
	if current_face.resource_type == new_type:
		cost_label.text = "Already this type!"
		return

	upgrade_requested.emit(die_index, selected_face_index, "change_type", new_type)
	type_selector.visible = false


func _on_increase_value_pressed() -> void:
	if selected_face_index < 0:
		return

	upgrade_requested.emit(die_index, selected_face_index, "increase_value", BagData.ResourceType.PENTACLES)


func refresh_after_upgrade() -> void:
	# Refresh the face display after an upgrade
	_populate_faces()

	if selected_face_index >= 0:
		_on_face_selected(selected_face_index)


func _on_close_pressed() -> void:
	closed.emit()


func _get_type_icon(type: BagData.ResourceType) -> String:
	match type:
		BagData.ResourceType.PENTACLES:
			return "⭐"
		BagData.ResourceType.DIAMONDS:
			return "💎"
		BagData.ResourceType.LEAVES:
			return "🍃"
		BagData.ResourceType.COINS:
			return "🪙"
		_:
			return "?"
