class_name Tray
extends HBoxContainer
## The active hand area holding 7 dice

const MAX_DICE: int = 7
const DIE_SCENE := preload("res://scenes/components/die.tscn")

signal die_clicked(die: Die)
signal selection_changed(selected_dice: Array[Die])

var dice: Array[Die] = []
var selected_dice: Array[Die] = []


func _ready() -> void:
	add_theme_constant_override("separation", 10)
	mouse_filter = Control.MOUSE_FILTER_PASS # Allows clicks to pass through if you click between dice

func add_die(die_data: DieData, rng: RandomNumberGenerator) -> Die:
	if dice.size() >= MAX_DICE:
		return null

	var die: Die = DIE_SCENE.instantiate()
	add_child(die)
	die.setup(die_data, rng)
	die.state = Die.State.IN_TRAY
	die.clicked.connect(_on_die_clicked)
	die.selection_changed.connect(_on_die_selection_changed)
	dice.append(die)
	return die


func remove_die(die: Die) -> void:
	if die in dice:
		dice.erase(die)
		if die in selected_dice:
			selected_dice.erase(die)
		die.clicked.disconnect(_on_die_clicked)
		die.selection_changed.disconnect(_on_die_selection_changed)
		remove_child(die)
		die.queue_free()


func clear() -> void:
	for die in dice.duplicate():
		remove_die(die)
	dice.clear()
	selected_dice.clear()


func release_dice_for_animation() -> Array[Die]:
	## Releases all dice for animation - disconnects signals and removes from tracking
	## but does NOT free them. Returns the dice array for the caller to manage.
	var released: Array[Die] = []
	for die in dice:
		die.clicked.disconnect(_on_die_clicked)
		die.selection_changed.disconnect(_on_die_selection_changed)
		released.append(die)
	dice.clear()
	selected_dice.clear()
	return released


func get_values() -> Array[int]:
	var values: Array[int] = []
	for die in dice:
		values.append(die.current_value)
	return values


func get_non_wild_values() -> Array[int]:
	var values: Array[int] = []
	for die in dice:
		if not _is_wild_die(die):
			values.append(die.current_value)
	return values


func get_wild_count() -> int:
	var count := 0
	for die in dice:
		if _is_wild_die(die):
			count += 1
	return count


func _is_wild_die(die: Die) -> bool:
	if die.die_data is UniqueDieData:
		var unique := die.die_data as UniqueDieData
		return unique.is_wild()
	return false


func get_selected_values() -> Array[int]:
	var values: Array[int] = []
	for die in selected_dice:
		values.append(die.current_value)
	return values


func get_dice_data() -> Array[DieData]:
	var data: Array[DieData] = []
	for die in dice:
		data.append(die.die_data)
	return data


func get_selected_dice_data() -> Array[DieData]:
	var data: Array[DieData] = []
	for die in selected_dice:
		data.append(die.die_data)
	return data


func roll_all(rng: RandomNumberGenerator) -> void:
	for die in dice:
		die.roll(rng)


func roll_selected(rng: RandomNumberGenerator) -> void:
	for die in selected_dice:
		die.roll(rng)


func deselect_all() -> void:
	for die in selected_dice.duplicate():
		die.deselect()
	selected_dice.clear()


func sort_by_value() -> void:
	# Sort dice array by current value
	dice.sort_custom(func(a: Die, b: Die) -> bool: return a.current_value < b.current_value)

	# Reorder children in the container
	for i in range(dice.size()):
		move_child(dice[i], i)


func get_lowest_die() -> Die:
	if dice.is_empty():
		return null

	var lowest: Die = dice[0]
	for die in dice:
		if die.current_value < lowest.current_value:
			lowest = die
	return lowest


func highlight_lowest() -> void:
	var lowest := get_lowest_die()
	if lowest:
		# Add visual indicator for lowest die
		lowest.modulate = Color(1.0, 0.7, 0.7)


func clear_highlights() -> void:
	for die in dice:
		if not die.is_selected:
			die.modulate = Color.WHITE


func is_full() -> bool:
	return dice.size() >= MAX_DICE


func count() -> int:
	return dice.size()


func selected_count() -> int:
	return selected_dice.size()


func _on_die_clicked(die: Die) -> void:
	die_clicked.emit(die)


func _on_die_selection_changed(die: Die, selected: bool) -> void:
	if selected and die not in selected_dice:
		selected_dice.append(die)
	elif not selected and die in selected_dice:
		selected_dice.erase(die)
	selection_changed.emit(selected_dice)
