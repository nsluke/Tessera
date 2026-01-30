class_name DieExplodedView
extends PanelContainer
## Displays a single die's 6 faces in an "unfolded cube" cross layout
## Used in the shop for selecting faces to upgrade

signal face_selected(die_index: int, face_index: int)

const FACE_SIZE := Vector2(60, 60)

# Face layout in cross pattern:
#       [4-Top]
# [3-L] [0-Front] [2-R] [1-Back]
#       [5-Bot]

var die_data: VulcanDieData = null
var die_index: int = -1
var selected_face_index: int = -1
var _face_buttons: Array[Button] = []

# Colors for each resource type (16-bit Zelda-inspired palette)
const RESOURCE_COLORS: Dictionary = {
	BagData.ResourceType.PENTACLES: Color(1.0, 0.85, 0.2, 0.5),   # Triforce gold
	BagData.ResourceType.DIAMONDS: Color(0.3, 0.5, 0.9, 0.5),     # Zora blue
	BagData.ResourceType.LEAVES: Color(0.2, 0.7, 0.3, 0.5),       # Kokiri green
	BagData.ResourceType.COINS: Color(0.85, 0.55, 0.25, 0.5),     # Rupee orange
}


func _ready() -> void:
	custom_minimum_size = Vector2(FACE_SIZE.x * 4 + 30, FACE_SIZE.y * 3 + 40)


func setup(die: VulcanDieData, index: int) -> void:
	die_data = die
	die_index = index
	selected_face_index = -1
	_build_layout()


func _build_layout() -> void:
	# Clear existing content
	for child in get_children():
		child.queue_free()
	_face_buttons.clear()

	if not die_data:
		return

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 2)
	add_child(main_vbox)

	# Die title
	var title := Label.new()
	title.text = "Die %d" % (die_index + 1)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_vbox.add_child(title)

	# Cross layout container
	var cross_container := Control.new()
	cross_container.custom_minimum_size = Vector2(FACE_SIZE.x * 4 + 15, FACE_SIZE.y * 3 + 10)
	main_vbox.add_child(cross_container)

	# Position faces in cross pattern
	# Row 0 (top): face 4 at column 1
	_add_face_button(cross_container, 4, 1, 0)

	# Row 1 (middle): faces 3, 0, 2, 1
	_add_face_button(cross_container, 3, 0, 1)
	_add_face_button(cross_container, 0, 1, 1)
	_add_face_button(cross_container, 2, 2, 1)
	_add_face_button(cross_container, 1, 3, 1)

	# Row 2 (bottom): face 5 at column 1
	_add_face_button(cross_container, 5, 1, 2)


func _add_face_button(container: Control, face_index: int, col: int, row: int) -> void:
	if face_index >= die_data.faces.size():
		return

	var face := die_data.faces[face_index]
	var btn := Button.new()

	# Position
	btn.position = Vector2(col * (FACE_SIZE.x + 5), row * (FACE_SIZE.y + 5))
	btn.custom_minimum_size = FACE_SIZE
	btn.size = FACE_SIZE

	# Content
	btn.text = "%s\n%d" % [face.get_resource_icon(), face.value]

	# Style with resource color
	var style := StyleBoxFlat.new()
	style.bg_color = RESOURCE_COLORS.get(face.resource_type, Color(0.3, 0.3, 0.3, 0.4))
	style.corner_radius_top_left = 6
	style.corner_radius_top_right = 6
	style.corner_radius_bottom_left = 6
	style.corner_radius_bottom_right = 6
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.5, 0.5, 0.5, 0.5)
	btn.add_theme_stylebox_override("normal", style)

	# Hover style
	var hover_style := style.duplicate()
	hover_style.border_color = Color(1, 1, 1, 0.8)
	btn.add_theme_stylebox_override("hover", hover_style)

	# Pressed style
	var pressed_style := style.duplicate()
	pressed_style.border_color = Color(1, 0.8, 0.2, 1)
	pressed_style.border_width_left = 3
	pressed_style.border_width_right = 3
	pressed_style.border_width_top = 3
	pressed_style.border_width_bottom = 3
	btn.add_theme_stylebox_override("pressed", pressed_style)

	btn.pressed.connect(_on_face_pressed.bind(face_index))

	container.add_child(btn)
	_face_buttons.append(btn)


func _on_face_pressed(face_index: int) -> void:
	selected_face_index = face_index
	_update_selection_highlight()
	face_selected.emit(die_index, face_index)


func _update_selection_highlight() -> void:
	# Map button index to face index based on layout order
	var face_indices: Array[int] = [4, 3, 0, 2, 1, 5]

	for i in range(_face_buttons.size()):
		var btn := _face_buttons[i]
		var face_idx: int = face_indices[i] if i < face_indices.size() else i

		if face_idx == selected_face_index:
			btn.modulate = Color(1.2, 1.2, 0.8)
		else:
			btn.modulate = Color.WHITE


func clear_selection() -> void:
	selected_face_index = -1
	_update_selection_highlight()


func refresh() -> void:
	_build_layout()
	if selected_face_index >= 0:
		_update_selection_highlight()
