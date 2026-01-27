class_name VulcanTray
extends HBoxContainer
## Container for Vulcan dice - holds and displays 3 VulcanDie instances

signal die_clicked(die: VulcanDie, index: int)

const VULCAN_DIE_SCENE = preload("res://scenes/components/vulcan_die.tscn")

var dice_nodes: Array[VulcanDie] = []


func _ready() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	add_theme_constant_override("separation", 20)


func setup(dice_data: Array[VulcanDieData]) -> void:
	_clear_dice()

	for i in range(dice_data.size()):
		var die_node: VulcanDie = VULCAN_DIE_SCENE.instantiate()
		add_child(die_node)
		die_node.setup(dice_data[i], i)
		die_node.clicked.connect(_on_die_clicked.bind(i))
		dice_nodes.append(die_node)


func roll_all(rng: RandomNumberGenerator) -> Array[DieFace]:
	var faces: Array[DieFace] = []

	for die_node in dice_nodes:
		var face := die_node.roll(rng)
		faces.append(face)

	return faces


func show_faces(faces: Array[DieFace]) -> void:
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
