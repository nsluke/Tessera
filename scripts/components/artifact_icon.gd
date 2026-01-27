class_name ArtifactIcon
extends PanelContainer
## Small icon displaying an owned artifact with tooltip

signal clicked(artifact: ArtifactData)

@onready var icon_label: Label = $VBox/IconLabel
@onready var name_label: Label = $VBox/NameLabel

var artifact_data: ArtifactData


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	gui_input.connect(_on_gui_input)


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(artifact_data)


func setup(artifact: ArtifactData) -> void:
	artifact_data = artifact
	_update_display()


func _update_display() -> void:
	if not artifact_data or not is_node_ready():
		return

	name_label.text = artifact_data.name

	# Set icon based on effect type
	match artifact_data.effect_type:
		ArtifactData.EffectType.PASSIVE:
			icon_label.text = "P"
		ArtifactData.EffectType.RESOURCE:
			icon_label.text = "R"
		ArtifactData.EffectType.DICE:
			icon_label.text = "D"

	# Color based on rarity
	modulate = artifact_data.get_rarity_color()

	# Set tooltip to show description
	tooltip_text = "%s\n%s" % [artifact_data.name, artifact_data.description]


func _on_mouse_entered() -> void:
	# Brighten on hover
	modulate = modulate.lightened(0.3)


func _on_mouse_exited() -> void:
	# Return to rarity color
	modulate = artifact_data.get_rarity_color()
