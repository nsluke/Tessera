class_name BagPopup
extends CanvasLayer
## Popup showing the contents of the player's dice bag

signal closed

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/MarginContainer/VBox/TitleLabel
@onready var dice_container: GridContainer = $Panel/MarginContainer/VBox/ScrollContainer/DiceGrid
@onready var close_button: Button = $Panel/MarginContainer/VBox/CloseButton
@onready var summary_label: Label = $Panel/MarginContainer/VBox/SummaryLabel

const DIE_COLORS: Dictionary = {
	4: Color(0.8, 0.2, 0.2),    # Red - d4
	6: Color(0.2, 0.6, 0.8),    # Blue - d6
	8: Color(0.2, 0.8, 0.4),    # Green - d8
	10: Color(0.8, 0.6, 0.2),   # Orange - d10
	12: Color(0.6, 0.2, 0.8),   # Purple - d12
	20: Color(0.9, 0.8, 0.2)    # Gold - d20
}


func _ready() -> void:
	close_button.pressed.connect(_on_close_pressed)
	visible = false


func open(bag: Array[DieData], graveyard: Array[DieData]) -> void:
	_clear_dice()
	_populate_dice(bag, graveyard)
	_update_summary(bag, graveyard)
	visible = true


func close() -> void:
	visible = false
	closed.emit()


func _clear_dice() -> void:
	for child in dice_container.get_children():
		child.queue_free()


func _populate_dice(bag: Array[DieData], graveyard: Array[DieData]) -> void:
	# Count dice by type
	var bag_counts: Dictionary = {}
	var graveyard_counts: Dictionary = {}

	for die_data in bag:
		var key := _get_die_key(die_data)
		bag_counts[key] = bag_counts.get(key, 0) + 1

	for die_data in graveyard:
		var key := _get_die_key(die_data)
		graveyard_counts[key] = graveyard_counts.get(key, 0) + 1

	# Get all unique dice types
	var all_keys: Array = []
	for key in bag_counts.keys():
		if key not in all_keys:
			all_keys.append(key)
	for key in graveyard_counts.keys():
		if key not in all_keys:
			all_keys.append(key)
	all_keys.sort()

	# Create display for each die type
	for key in all_keys:
		var in_bag: int = bag_counts.get(key, 0)
		var in_graveyard: int = graveyard_counts.get(key, 0)
		_add_die_display(key, in_bag, in_graveyard)


func _get_die_key(die_data: DieData) -> String:
	if die_data is UniqueDieData:
		var unique := die_data as UniqueDieData
		if not unique.special_name.is_empty():
			return unique.special_name
	return "d%d" % die_data.faces


func _add_die_display(die_key: String, in_bag: int, in_graveyard: int) -> void:
	var container := PanelContainer.new()
	container.custom_minimum_size = Vector2(100, 80)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	container.add_child(vbox)

	# Die name/type
	var name_label := Label.new()
	name_label.text = die_key
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(name_label)

	# Count display
	var count_label := Label.new()
	count_label.text = "%d in bag" % in_bag
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count_label.add_theme_font_size_override("font_size", 14)
	if in_bag == 0:
		count_label.modulate = Color(0.5, 0.5, 0.5)
	vbox.add_child(count_label)

	# Graveyard count if any
	if in_graveyard > 0:
		var grave_label := Label.new()
		grave_label.text = "(%d used)" % in_graveyard
		grave_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		grave_label.add_theme_font_size_override("font_size", 12)
		grave_label.modulate = Color(0.6, 0.6, 0.6)
		vbox.add_child(grave_label)

	# Color based on die type
	var faces := _get_faces_from_key(die_key)
	if faces > 0:
		container.modulate = DIE_COLORS.get(faces, Color.WHITE)
	else:
		# Unique die - use a special color
		container.modulate = Color(0.8, 0.6, 0.9)

	dice_container.add_child(container)


func _get_faces_from_key(die_key: String) -> int:
	if die_key.begins_with("d"):
		return die_key.substr(1).to_int()
	return 0


func _update_summary(bag: Array[DieData], graveyard: Array[DieData]) -> void:
	var total := bag.size() + graveyard.size()
	summary_label.text = "Total: %d dice (%d in bag, %d used)" % [total, bag.size(), graveyard.size()]


func _on_close_pressed() -> void:
	close()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
