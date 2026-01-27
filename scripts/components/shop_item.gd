class_name ShopItem
extends PanelContainer
## A single purchasable item in the shop

signal item_clicked(item: ShopItem)
signal purchase_requested(item: ShopItem)

@onready var name_label: Label = $VBox/NameLabel
@onready var icon_label: Label = $VBox/IconLabel
@onready var cost_label: Label = $VBox/CostLabel
@onready var rarity_label: Label = $VBox/RarityLabel
@onready var buy_button: Button = $VBox/BuyButton

var artifact_data: ArtifactData
var _can_afford: bool = false


func _ready() -> void:
	buy_button.pressed.connect(_on_buy_pressed)
	gui_input.connect(_on_gui_input)


func setup(artifact: ArtifactData, player_coins: int) -> void:
	artifact_data = artifact
	_update_display()
	update_affordability(player_coins)


func _update_display() -> void:
	if not artifact_data:
		return

	name_label.text = artifact_data.name
	cost_label.text = "%d coins" % artifact_data.cost
	rarity_label.text = artifact_data.get_rarity_name()
	rarity_label.modulate = artifact_data.get_rarity_color()

	# Set icon based on effect type
	match artifact_data.effect_type:
		ArtifactData.EffectType.PASSIVE:
			icon_label.text = "P"  # Passive
		ArtifactData.EffectType.RESOURCE:
			icon_label.text = "R"  # Resource
		ArtifactData.EffectType.DICE:
			icon_label.text = "D"  # Dice


func update_affordability(player_coins: int) -> void:
	_can_afford = player_coins >= artifact_data.cost
	buy_button.disabled = not _can_afford

	if _can_afford:
		buy_button.modulate = Color.WHITE
	else:
		buy_button.modulate = Color(0.5, 0.5, 0.5)


func get_description() -> String:
	if not artifact_data:
		return ""
	return artifact_data.description


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			item_clicked.emit(self)


func _on_buy_pressed() -> void:
	if _can_afford:
		purchase_requested.emit(self)
