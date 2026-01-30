class_name VulcanTray3D
extends SubViewportContainer
## 3D container for Vulcan dice using SubViewport
## Handles dice display, roll animations, and score popups

signal die_clicked(die: VulcanDie3D, index: int)
signal all_dice_landed  # Emitted after dice land AND score popups complete

const VULCAN_DIE_3D_SCENE = preload("res://scenes/vulcan/vulcan_die_3d.tscn")
const SCORE_POPUP_SCENE = preload("res://scenes/vulcan/score_popup.tscn")

# =============================================================================
# LAYOUT SETTINGS
# =============================================================================
const DIE_SPACING := 4.0              # Distance between dice centers
const DIE_Y_OFFSET := 1.5             # Height above ground plane

# =============================================================================
# SCORE POPUP SETTINGS
# =============================================================================
const POPUP_OFFSET := Vector2(0, -80)  # Offset from die center (upward)

# Colors for score popups (matches die face colors)
const POPUP_COLORS: Dictionary = {
	BagData.ResourceType.PENTACLES: Color(1.0, 0.85, 0.2),
	BagData.ResourceType.DIAMONDS: Color(0.4, 0.6, 1.0),
	BagData.ResourceType.LEAVES: Color(0.3, 0.85, 0.4),
	BagData.ResourceType.COINS: Color(1.0, 0.65, 0.3),
}

@onready var sub_viewport: SubViewport = $SubViewport
@onready var dice_container: Node3D = $SubViewport/DiceWorld/DiceContainer
@onready var camera: Camera3D = $SubViewport/DiceWorld/Camera3D

var dice_nodes: Array[VulcanDie3D] = []
var _pending_animations: int = 0
var _current_faces: Array[DieFace] = []
var _popup_queue: Array[Dictionary] = []
var _is_showing_popups: bool = false


func _ready() -> void:
	stretch = true
	if sub_viewport:
		sub_viewport.transparent_bg = false


func setup(dice_data: Array[VulcanDieData]) -> void:
	## Setup the tray with dice data (called when tray changes)
	_clear_dice()
	_current_faces.clear()

	var num_dice := dice_data.size()
	var total_width := (num_dice - 1) * DIE_SPACING

	for i in range(num_dice):
		var die_node: VulcanDie3D = VULCAN_DIE_3D_SCENE.instantiate()
		dice_container.add_child(die_node)

		var x_pos := -total_width / 2.0 + i * DIE_SPACING
		var landing_pos := Vector3(x_pos, DIE_Y_OFFSET, 0)

		die_node.landing_position = landing_pos
		die_node.position = landing_pos

		die_node.animation_finished.connect(_on_die_animation_finished)
		die_node.setup(dice_data[i], i)
		dice_nodes.append(die_node)


func display_roll(faces: Array[DieFace]) -> void:
	## Display rolled faces with animation
	_current_faces = faces.duplicate()
	_pending_animations = mini(faces.size(), dice_nodes.size())

	for i in range(_pending_animations):
		dice_nodes[i].show_face_with_animation(faces[i])


func _on_die_animation_finished() -> void:
	_pending_animations -= 1
	if _pending_animations <= 0:
		_pending_animations = 0
		# Start score popup sequence
		_start_score_popups()


func _start_score_popups() -> void:
	## Build popup queue and start showing them left to right
	_popup_queue.clear()

	for i in range(mini(_current_faces.size(), dice_nodes.size())):
		var face := _current_faces[i]
		var die_node := dice_nodes[i]

		# Get screen position of die
		var screen_pos := _get_die_screen_position(die_node)

		_popup_queue.append({
			"icon": face.get_resource_icon(),
			"value": face.value,
			"resource_type": face.resource_type,
			"position": screen_pos + POPUP_OFFSET
		})

	if _popup_queue.is_empty():
		all_dice_landed.emit()
	else:
		_is_showing_popups = true
		_show_next_popup()


func _get_die_screen_position(die_node: VulcanDie3D) -> Vector2:
	## Convert 3D die position to 2D screen position
	if not camera or not sub_viewport:
		return Vector2.ZERO

	var world_pos := die_node.global_position
	var screen_pos := camera.unproject_position(world_pos)

	return screen_pos


func _show_next_popup() -> void:
	if _popup_queue.is_empty():
		_is_showing_popups = false
		all_dice_landed.emit()
		return

	var popup_data: Dictionary = _popup_queue.pop_front()

	var popup: ScorePopup = SCORE_POPUP_SCENE.instantiate()
	add_child(popup)

	# Position popup
	popup.position = popup_data["position"]
	popup.pivot_offset = popup.size / 2

	# Get color for resource type
	var color: Color = POPUP_COLORS.get(popup_data["resource_type"], Color.WHITE)

	# Setup and play
	var speed := GameConfig.get_score_speed()
	popup.setup(popup_data["icon"], popup_data["value"], color, speed)
	popup.play()

	# Schedule next popup
	var delay := popup.get_delay_before_next()
	get_tree().create_timer(delay).timeout.connect(_show_next_popup)


func show_faces(faces: Array[DieFace]) -> void:
	## Display faces without animation (for restoring state)
	for i in range(mini(faces.size(), dice_nodes.size())):
		dice_nodes[i].show_face(faces[i])


func _clear_dice() -> void:
	for die_node in dice_nodes:
		die_node.queue_free()
	dice_nodes.clear()


func get_die_count() -> int:
	return dice_nodes.size()


func refresh_dice() -> void:
	for die_node in dice_nodes:
		die_node.refresh_faces()
