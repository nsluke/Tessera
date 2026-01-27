class_name BagCard
extends PanelContainer
## Card displaying a bag option in the selection screen

signal selected(bag: BagData)
signal play_pressed(bag: BagData)

@onready var icon_label: Label = $VBox/IconLabel
@onready var name_label: Label = $VBox/NameLabel
@onready var dice_count_label: Label = $VBox/DiceCountLabel
@onready var mode_label: Label = $VBox/ModeLabel
@onready var play_button: Button = $VBox/PlayButton

var bag_data: BagData


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	gui_input.connect(_on_gui_input)
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)


func setup(bag: BagData) -> void:
	bag_data = bag
	_update_display()


func _update_display() -> void:
	if not bag_data or not is_node_ready():
		return

	icon_label.text = bag_data.icon
	name_label.text = bag_data.name
	dice_count_label.text = "%d dice" % bag_data.get_total_dice()
	mode_label.text = _get_mode_display_name(bag_data.game_mode)
	mode_label.add_theme_color_override("font_color", _get_mode_color(bag_data.game_mode))

	# Set tooltip with mode-specific info
	tooltip_text = _get_mode_tooltip(bag_data.game_mode)

	if not bag_data.unlocked:
		modulate = Color(0.5, 0.5, 0.5)
		play_button.disabled = true
		play_button.text = "Locked"


func _get_mode_display_name(mode: BagData.GameMode) -> String:
	match mode:
		BagData.GameMode.STANDARD:
			return "Hand Types"
		BagData.GameMode.YAHTZEE:
			return "Categories"
		BagData.GameMode.VULCAN:
			return "Dice Building"
		_:
			return "Unknown"


func _get_mode_color(mode: BagData.GameMode) -> Color:
	match mode:
		BagData.GameMode.STANDARD:
			return Color(0.5, 0.8, 1.0)  # Light blue
		BagData.GameMode.YAHTZEE:
			return Color(0.8, 0.6, 1.0)  # Light purple
		BagData.GameMode.VULCAN:
			return Color(1.0, 0.6, 0.3)  # Orange
		_:
			return Color.WHITE


func _get_mode_tooltip(mode: BagData.GameMode) -> String:
	match mode:
		BagData.GameMode.STANDARD:
			return "Score poker-style hands with polyhedral dice.\nDraw, discard, and reroll to build the best hand."
		BagData.GameMode.YAHTZEE:
			return "Fill scoring categories with d6 dice.\nEach category can only be scored once per game."
		BagData.GameMode.VULCAN:
			return "Build your dice by upgrading faces!\nCollect Pentacles to meet targets.\nSpend Diamonds, Leaves, and Coins to upgrade."
		_:
			return ""


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		selected.emit(bag_data)


func _on_play_pressed() -> void:
	if bag_data.unlocked:
		play_pressed.emit(bag_data)


func _on_mouse_entered() -> void:
	if bag_data and bag_data.unlocked:
		modulate = Color(1.2, 1.2, 1.2)
		selected.emit(bag_data)


func _on_mouse_exited() -> void:
	if bag_data and bag_data.unlocked:
		modulate = Color.WHITE
