class_name VulcanDie3D
extends Node3D
## 3D visual representation of a Vulcan die with physics-like throw animation
## Uses Marker3D nodes on each face to detect orientation

signal animation_finished

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D
@onready var face_labels_container: Node3D = $FaceLabels

# Marker3D nodes positioned at center of each face, pointing outward
# Used to detect which face is up (highest Y = facing up)
@onready var face_markers: Array[Marker3D] = []

var face_labels: Array[Node3D] = []
var die_data: VulcanDieData = null
var current_face: DieFace = null
var die_index: int = 0
var is_rolling: bool = false

# Landing position (set by tray when spawning)
var landing_position: Vector3 = Vector3.ZERO

# Camera tilt angle (camera looks down at 45 degrees)
const CAMERA_TILT := PI / 4  # 45 degrees

# Pre-calculated rotations for each face to point TOWARD THE CAMERA
# Camera is at 45° above, so faces tilt 45° toward viewer for direct visibility
# Base rotation gets face pointing +Y, then we tilt toward camera (-X rotation)
const FACE_ROTATIONS: Dictionary = {
	0: Vector3(-PI / 2 + CAMERA_TILT, 0, 0),   # Front face toward camera
	1: Vector3(PI / 2 + CAMERA_TILT, 0, 0),    # Back face toward camera
	2: Vector3(CAMERA_TILT, 0, -PI / 2),       # Right face toward camera
	3: Vector3(CAMERA_TILT, 0, PI / 2),        # Left face toward camera
	4: Vector3(CAMERA_TILT, 0, 0),             # Top face toward camera
	5: Vector3(PI + CAMERA_TILT, 0, 0),        # Bottom face toward camera
}

# Colors for each resource type (16-bit Zelda-inspired palette)
const RESOURCE_COLORS: Dictionary = {
	BagData.ResourceType.PENTACLES: Color(1.0, 0.85, 0.2),    # Triforce gold
	BagData.ResourceType.DIAMONDS: Color(0.3, 0.5, 0.9),      # Zora blue
	BagData.ResourceType.LEAVES: Color(0.2, 0.7, 0.3),        # Kokiri green
	BagData.ResourceType.COINS: Color(0.85, 0.55, 0.25),      # Rupee orange
}

# Animation parameters
const THROW_DURATION := 0.6       # Time for die to fly through air
const SPIN_SPEED := 14.0          # Radians per second for tumbling
const SETTLE_DURATION := 0.25     # Time to settle after landing
const CASCADE_DELAY := 0.1        # Delay between dice throws


func _ready() -> void:
	if face_labels_container:
		face_labels.append(face_labels_container.get_node("FaceFront"))
		face_labels.append(face_labels_container.get_node("FaceBack"))
		face_labels.append(face_labels_container.get_node("FaceRight"))
		face_labels.append(face_labels_container.get_node("FaceLeft"))
		face_labels.append(face_labels_container.get_node("FaceTop"))
		face_labels.append(face_labels_container.get_node("FaceBottom"))

		# Get face markers for orientation detection
		for face_node in face_labels:
			var marker := face_node as Marker3D
			if marker:
				face_markers.append(marker)

	_setup_die_material()


func _setup_die_material() -> void:
	var material := StandardMaterial3D.new()
	# 16-bit Zelda-inspired cream/parchment color
	#material.albedo_color = Color(0.92, 0.85, 0.7)
	material.albedo_color = Color(1, 1, 1)
	material.metallic = 0.0
	material.roughness = 0.9
	# Flat shading for retro look
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_VERTEX
	if mesh_instance:
		mesh_instance.material_override = material


func setup(data: VulcanDieData, index: int) -> void:
	die_data = data
	die_index = index
	_update_face_labels()


func _update_face_labels() -> void:
	if not die_data:
		return

	for i in range(mini(die_data.faces.size(), face_labels.size())):
		var face := die_data.faces[i]
		var label_node: Node3D = face_labels[i]

		var icon_label: Label3D = label_node.get_node_or_null("IconLabel")
		var value_label: Label3D = label_node.get_node_or_null("ValueLabel")

		if icon_label:
			icon_label.text = face.get_resource_icon()
			icon_label.modulate = RESOURCE_COLORS.get(face.resource_type, Color.WHITE)

		if value_label:
			value_label.text = str(face.value)


func show_face(face: DieFace) -> void:
	## Display a face without animation (for state restoration)
	current_face = face
	var face_index := _find_face_index(face)
	if face_index >= 0:
		rotation = FACE_ROTATIONS[face_index]
	position = landing_position


func show_face_with_animation(face: DieFace) -> void:
	## Display a face with throw animation
	current_face = face
	var target_face_index := _find_face_index(face)
	if target_face_index < 0:
		target_face_index = 0

	_play_throw_animation(target_face_index)


func _find_face_index(target_face: DieFace) -> int:
	if not die_data:
		return -1

	for i in range(die_data.faces.size()):
		var face := die_data.faces[i]
		if face.resource_type == target_face.resource_type and face.value == target_face.value:
			return i

	return -1


func _play_throw_animation(target_face_index: int) -> void:
	is_rolling = true

	# Target rotation: face toward camera, with random Y spin for variety
	var target_rotation: Vector3 = FACE_ROTATIONS.get(target_face_index, Vector3.ZERO)
	var random_y_spin := snappedf(randf_range(0, TAU), PI / 2)  # Snap to 90° increments
	target_rotation.y += random_y_spin

	# Starting position: above and behind the landing spot
	var start_pos := landing_position + Vector3(randf_range(-0.5, 0.5), 8, -6)

	# Random starting rotation for chaotic entry
	var start_rot := Vector3(randf_range(0, TAU), randf_range(0, TAU), randf_range(0, TAU))

	# Random spin axis for tumbling
	var spin_axis := Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
	var total_spin := SPIN_SPEED * THROW_DURATION

	# Stagger dice throws
	var delay := die_index * CASCADE_DELAY

	# Set initial state
	position = start_pos
	rotation = start_rot

	var tween := create_tween()
	tween.set_parallel(false)

	# Delay for cascade effect
	if delay > 0:
		tween.tween_interval(delay)

	# === PHASE 1: Flight with chaotic tumble ===
	# Die flies in parabolic arc while spinning randomly
	tween.tween_method(
		func(t: float): _update_flight_tumble(t, start_pos, landing_position, start_rot, spin_axis, total_spin),
		0.0, 1.0, THROW_DURATION
	).set_trans(Tween.TRANS_LINEAR)

	# === PHASE 2: Settle to final rotation ===
	# Die "tips over" to show the correct face - this is where we go to target
	tween.tween_property(self, "rotation", target_rotation, SETTLE_DURATION).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

	# Small bounce during settle for physicality
	var bounce_up := landing_position + Vector3(0, 0.4, 0)
	tween.parallel().tween_property(self, "position", bounce_up, SETTLE_DURATION * 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", landing_position, SETTLE_DURATION * 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

	tween.finished.connect(func():
		position = landing_position
		rotation = target_rotation
		is_rolling = false
		animation_finished.emit()
	)


func _update_flight_tumble(t: float, start_pos: Vector3, end_pos: Vector3, start_rot: Vector3, spin_axis: Vector3, total_spin: float) -> void:
	## Update die position and rotation during flight phase (pure chaotic tumble)

	# Parabolic arc for gravity effect - peaks at t=0.5
	var arc_height := 4.0
	var horizontal := start_pos.lerp(end_pos, t)
	var vertical_offset := arc_height * 4.0 * t * (1.0 - t)
	position = Vector3(horizontal.x, horizontal.y + vertical_offset, horizontal.z)

	# Chaotic rotation - just spin around the random axis
	var current_spin := total_spin * t
	var spin_quat := Quaternion(spin_axis, current_spin)
	var start_quat := Quaternion.from_euler(start_rot)
	var tumble_quat := spin_quat * start_quat
	rotation = tumble_quat.get_euler()


func get_face_up_index() -> int:
	## Returns which face is currently pointing up (highest Y in world space)
	## Uses the face label positions as markers
	var highest_y := -INF
	var highest_index := 0

	for i in range(face_labels.size()):
		var face_node: Node3D = face_labels[i]
		var world_pos := face_node.global_position
		if world_pos.y > highest_y:
			highest_y = world_pos.y
			highest_index = i

	return highest_index


func refresh_faces() -> void:
	_update_face_labels()
