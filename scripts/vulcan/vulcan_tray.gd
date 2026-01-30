class_name VulcanTray
extends HBoxContainer
## Container for Vulcan dice - displays VulcanDie instances
## This is a pure display component - it reacts to VulcanManager state changes.

signal die_clicked(die: VulcanDie, index: int)

const VULCAN_DIE_SCENE = preload("res://scenes/vulcan/vulcan_die.tscn")

var dice_nodes: Array[VulcanDie] = []


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 20)


func setup(dice_data: Array[VulcanDieData]) -> void:
	## Setup the tray with dice data (called when tray changes)
	_clear_dice()

	for i in range(dice_data.size()):
		var die_node: VulcanDie = VULCAN_DIE_SCENE.instantiate()
		add_child(die_node)
		die_node.setup(dice_data[i], i)
		die_node.clicked.connect(_on_die_clicked.bind(i))
		dice_nodes.append(die_node)


func display_roll(faces: Array[DieFace]) -> void:
	## Display rolled faces with animation. Called when VulcanManager emits roll_complete.
	for i in range(mini(faces.size(), dice_nodes.size())):
		dice_nodes[i].show_face_with_animation(faces[i])


func show_faces(faces: Array[DieFace]) -> void:
	## Display faces without animation (for restoring state)
	for i in range(mini(faces.size(), dice_nodes.size())):
		dice_nodes[i].show_face(faces[i])


func _clear_dice() -> void:
	for die_node in dice_nodes:
		die_node.queue_free()
	dice_nodes.clear()


func _on_die_clicked(index: int) -> void:
	if index >= 0 and index < dice_nodes.size():
		die_clicked.emit(dice_nodes[index], index)


func get_die_count() -> int:
	return dice_nodes.size()
