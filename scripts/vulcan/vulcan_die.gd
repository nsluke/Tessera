class_name VulcanDie
extends Control
## Visual representation of a Vulcan die showing resource icon and value

signal clicked(die: VulcanDie)

@onready var background: Panel = $Background
@onready var icon_label: Label = $VBox/IconLabel
@onready var value_label: Label = $VBox/ValueLabel

var die_data: VulcanDieData = null
var current_face: DieFace = null
var die_index: int = 0  # Position in tray (0, 1, 2)

# Visual state
var is_rolling: bool = false


func _ready() -> void:
	gui_input.connect(_on_gui_input)


func setup(data: VulcanDieData, index: int) -> void:
	die_data = data
	die_index = index


func show_face(face: DieFace) -> void:
	## Display a face without animation (for state restoration)
	current_face = face
	_update_display()


func show_face_with_animation(face: DieFace) -> void:
	## Display a face with roll animation (called after VulcanManager rolls)
	current_face = face
	_play_roll_animation()


func _update_display() -> void:
	if not current_face:
		icon_label.text = "?"
		value_label.text = ""
		return

	icon_label.text = current_face.get_resource_icon()
	value_label.text = str(current_face.value)
	_update_background_color()


func _update_background_color() -> void:
	if not current_face:
		return

	var color: Color
	match current_face.resource_type:
		BagData.ResourceType.PENTACLES:
			color = Color(1.0, 0.85, 0.2, 0.4)  # Triforce gold
		BagData.ResourceType.DIAMONDS:
			color = Color(0.3, 0.5, 0.9, 0.4)   # Zora blue
		BagData.ResourceType.LEAVES:
			color = Color(0.2, 0.7, 0.3, 0.4)   # Kokiri green
		BagData.ResourceType.COINS:
			color = Color(0.85, 0.55, 0.25, 0.4) # Rupee orange
		_:
			color = Color(0.4, 0.4, 0.4, 0.4)  # Gray

	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	background.add_theme_stylebox_override("panel", style)


func _play_roll_animation() -> void:
	is_rolling = true

	var tween := create_tween()
	tween.set_parallel(true)

	# Spin effect
	tween.tween_property(self, "rotation", TAU, 0.3).from(0.0)
	tween.tween_property(self, "scale", Vector2(1.2, 1.2), 0.15).set_trans(Tween.TRANS_QUAD)
	tween.chain().tween_property(self, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_QUAD)

	tween.finished.connect(func():
		is_rolling = false
		rotation = 0
		_update_display()
	)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			clicked.emit(self)
