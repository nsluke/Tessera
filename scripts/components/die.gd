class_name Die
extends Control
## Visual representation of a die in the game

enum State { IN_BAG, IN_TRAY, IN_GRAVEYARD }

signal clicked(die: Die)
signal selection_changed(die: Die, selected: bool)

@export var die_data: DieData

var current_value: int = 1
var is_selected: bool = false
var state: State = State.IN_BAG

@onready var click_area: Button = $ClickArea
@onready var visuals: Control = $Visuals
@onready var background: ColorRect = $Visuals/Background
@onready var value_label: Label = $Visuals/ValueLabel
@onready var faces_label: Label = $Visuals/FacesLabel

const SELECTED_OFFSET := Vector2(0, -10)
const BASE_SIZE := Vector2(80, 80)
const COLORS: Dictionary = {
	4: Color(0.8, 0.2, 0.2),    # Red - d4
	6: Color(0.2, 0.6, 0.8),    # Blue - d6
	8: Color(0.2, 0.8, 0.4),    # Green - d8
	10: Color(0.8, 0.6, 0.2),   # Orange - d10
	12: Color(0.6, 0.2, 0.8),   # Purple - d12
	20: Color(0.9, 0.8, 0.2)    # Gold - d20
}


func _ready() -> void:
	custom_minimum_size = BASE_SIZE
	click_area.pressed.connect(_on_click_area_pressed)
	click_area.mouse_entered.connect(_on_mouse_entered)
	click_area.mouse_exited.connect(_on_mouse_exited)
	_update_display()


func setup(data: DieData, rng: RandomNumberGenerator) -> void:
	die_data = data
	roll(rng)


func roll(rng: RandomNumberGenerator) -> void:
	if die_data:
		current_value = die_data.roll(rng)
		_update_display()
		_play_roll_animation()


func set_value(value: int) -> void:
	current_value = clampi(value, 1, die_data.faces if die_data else 6)
	_update_display()


func select() -> void:
	if not is_selected:
		is_selected = true
		_update_selection_visual()
		selection_changed.emit(self, true)


func deselect() -> void:
	if is_selected:
		is_selected = false
		_update_selection_visual()
		selection_changed.emit(self, false)


func toggle_selection() -> void:
	if is_selected:
		deselect()
	else:
		select()


func get_faces() -> int:
	return die_data.faces if die_data else 6


func _update_display() -> void:
	if not is_node_ready():
		return

	value_label.text = str(current_value)

	var faces := get_faces()

	# Check if this is a unique die with a special name
	if die_data is UniqueDieData:
		var unique_data := die_data as UniqueDieData
		if not unique_data.special_name.is_empty():
			faces_label.text = unique_data.special_name
		else:
			faces_label.text = "d%d" % faces
	else:
		faces_label.text = "d%d" % faces

	# Set color - use die_data color if set, otherwise use default colors
	if background and die_data:
		if die_data.color != Color.WHITE:
			background.color = die_data.color
		else:
			background.color = COLORS.get(die_data.faces, Color.GRAY)


func _update_selection_visual() -> void:
	var target_offset = Vector2(0, -15) if is_selected else Vector2.ZERO
	
	# We tween the VISUALS node, leaving 'self' (the root) exactly where HBox wants it
	var tween = create_tween()
	tween.tween_property(visuals, "position", target_offset, 0.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	
	if is_selected:
		modulate = Color(1.2, 1.2, 1.2)
	else:
		modulate = Color.WHITE


func _play_roll_animation() -> void:
	var tween := create_tween()
	tween.tween_property(self, "rotation", TAU, 0.3).from(0.0)
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.3).from(Vector2(0.5, 0.5))


func play_score_animation(delay: float = 0.0) -> Tween:
	## Plays a scoring animation - die flies up, spins, glows, and fades out
	var tween := create_tween()
	tween.set_parallel(true)

	# Initial delay for staggered effect
	if delay > 0:
		tween.tween_interval(delay)

	# Glow bright
	tween.tween_property(self, "modulate", Color(1.5, 1.5, 1.0), 0.15).set_delay(delay)

	# Float up and spin
	tween.tween_property(self, "position:y", position.y - 80, 0.4).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation", TAU * 2, 0.5).set_delay(delay)

	# Scale up slightly then down
	tween.tween_property(self, "scale", Vector2(1.3, 1.3), 0.2).set_delay(delay)
	tween.tween_property(self, "scale", Vector2(0.0, 0.0), 0.3).set_delay(delay + 0.2)

	# Fade out
	tween.tween_property(self, "modulate:a", 0.0, 0.3).set_delay(delay + 0.2)

	return tween


func play_highlight_animation(is_lowest: bool = false) -> Tween:
	## Plays a highlight animation for the scoring breakdown
	var tween := create_tween()
	var highlight_color := Color(1.0, 0.5, 0.5) if is_lowest else Color(1.5, 1.5, 1.0)

	tween.tween_property(self, "modulate", highlight_color, 0.15)
	tween.tween_property(self, "scale", Vector2(1.15, 1.15), 0.1)
	tween.tween_property(self, "scale", Vector2.ONE, 0.1)

	return tween


func reset_visual_state() -> void:
	## Resets die to normal visual state after animations
	modulate = Color.WHITE
	scale = Vector2.ONE
	rotation = 0.0


func _on_mouse_entered() -> void:
	if not is_selected:
		modulate = Color(1.1, 1.1, 1.1)


func _on_mouse_exited() -> void:
	if not is_selected:
		modulate = Color.WHITE


func _on_click_area_pressed() -> void:
	print("Die clicked: ", current_value)  # Debug
	clicked.emit(self)
	toggle_selection()
