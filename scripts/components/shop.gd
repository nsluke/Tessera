class_name Shop
extends CanvasLayer
## Shop UI for purchasing artifacts between subrounds

signal item_purchased(artifact: ArtifactData)
signal shop_closed

const SHOP_ITEM_SCENE = preload("res://scenes/components/shop_item.tscn")

@onready var panel: PanelContainer = $Panel
@onready var title_label: Label = $Panel/MarginContainer/VBox/TitleBar/TitleLabel
@onready var coins_label: Label = $Panel/MarginContainer/VBox/TitleBar/CoinsLabel
@onready var items_container: HBoxContainer = $Panel/MarginContainer/VBox/ItemsContainer
@onready var description_label: Label = $Panel/MarginContainer/VBox/DescriptionPanel/DescriptionLabel
@onready var continue_button: Button = $Panel/MarginContainer/VBox/ContinueButton

var _current_coins: int = 0
var _shop_items: Array[ShopItem] = []
var _selected_item: ShopItem = null


func _ready() -> void:
	continue_button.pressed.connect(_on_continue_pressed)
	visible = false


func open(coins: int, artifacts: Array[ArtifactData], round_num: int = 1, subround_num: int = 1) -> void:
	_current_coins = coins
	_update_coins_display()
	title_label.text = "SHOP - Round %d-%d" % [round_num, subround_num]

	# Clear existing items
	_clear_items()

	# Create shop items
	for artifact in artifacts:
		_add_shop_item(artifact)

	# Clear description
	_selected_item = null
	description_label.text = "Click an item to see its description"

	visible = true


func close() -> void:
	visible = false
	_clear_items()
	shop_closed.emit()


func update_coins(new_amount: int) -> void:
	_current_coins = new_amount
	_update_coins_display()

	# Update affordability for all items
	for item in _shop_items:
		item.update_affordability(_current_coins)


func _update_coins_display() -> void:
	coins_label.text = "Coins: %d" % _current_coins


func _clear_items() -> void:
	for item in _shop_items:
		item.queue_free()
	_shop_items.clear()


func _add_shop_item(artifact: ArtifactData) -> void:
	var item = SHOP_ITEM_SCENE.instantiate() as ShopItem
	items_container.add_child(item)
	item.setup(artifact, _current_coins)
	item.item_clicked.connect(_on_item_clicked)
	item.purchase_requested.connect(_on_purchase_requested)
	_shop_items.append(item)


func _on_item_clicked(item: ShopItem) -> void:
	_selected_item = item
	description_label.text = item.get_description()

	# Visual feedback for selection
	for shop_item in _shop_items:
		if shop_item == item:
			shop_item.modulate = Color(1.2, 1.2, 1.2)
		else:
			shop_item.modulate = Color.WHITE


func _on_purchase_requested(item: ShopItem) -> void:
	if _current_coins < item.artifact_data.cost:
		return

	# Deduct coins
	_current_coins -= item.artifact_data.cost
	_update_coins_display()

	# Emit purchase signal
	item_purchased.emit(item.artifact_data)

	# Remove the item from shop
	_shop_items.erase(item)
	item.queue_free()

	# Update affordability for remaining items
	for remaining_item in _shop_items:
		remaining_item.update_affordability(_current_coins)

	# Clear selection if it was the purchased item
	if _selected_item == item:
		_selected_item = null
		description_label.text = "Click an item to see its description"


func _on_continue_pressed() -> void:
	close()
