extends Control
## Bag selection screen - choose starting dice configuration

signal bag_selected(bag: BagData)

@onready var title_label: Label = $VBox/TitleLabel
@onready var bags_container: HBoxContainer = $VBox/BagsContainer
@onready var back_button: Button = $VBox/BackButton
@onready var description_label: Label = $VBox/DescriptionPanel/DescriptionLabel

const BAG_CARD_SCENE = preload("res://scenes/components/bag_card.tscn")

var _available_bags: Array[BagData] = []
var _selected_bag: BagData = null


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	_initialize_bags()
	_populate_bag_cards()


func _initialize_bags() -> void:
	# Standard bag - the default balanced configuration
	var standard := BagData.new()
	standard.id = "standard"
	standard.name = "Standard"
	standard.description = "The classic balanced bag.\n4 of each die type from d4 to d20.\nA great starting point for new players."
	standard.icon = "⚖️"
	standard.dice_config = { 4: 4, 6: 4, 8: 4, 10: 4, 12: 4, 20: 4 }
	standard.game_mode = BagData.GameMode.STANDARD
	standard.scoring_type = BagData.ScoringType.HAND_TYPES
	standard.tray_size = 7
	standard.hands_per_subround = 3
	standard.discards_per_subround = 2
	standard.rerolls_per_subround = 2
	_available_bags.append(standard)

	# Yahtzee bag - category-based scoring with all d6
	var yahtzee := BagData.new()
	yahtzee.id = "yahtzee"
	yahtzee.name = "Boxcars"
	yahtzee.description = "Nothing but six-shooters.\n28 standard d6 dice.\nYahtzee-style category scoring."
	yahtzee.icon = "🎲"
	yahtzee.dice_config = { 6: 28 }
	yahtzee.game_mode = BagData.GameMode.YAHTZEE
	yahtzee.scoring_type = BagData.ScoringType.CATEGORIES
	yahtzee.tray_size = 7
	yahtzee.hands_per_subround = 3
	yahtzee.discards_per_subround = 2
	yahtzee.rerolls_per_subround = 2
	_available_bags.append(yahtzee)

	# Vulcan bag - dice-building with resource collection
	var vulcan := BagData.new()
	vulcan.id = "vulcan"
	vulcan.name = "Vulcan"
	vulcan.description = "Forge your destiny.\n3 dice with upgradeable faces.\nCollect Pentacles to win, spend other resources to upgrade."
	vulcan.icon = "🔥"
	vulcan.dice_config = { 6: 3 }  # 3 d6 to start
	vulcan.game_mode = BagData.GameMode.VULCAN
	vulcan.scoring_type = BagData.ScoringType.RESOURCES
	vulcan.tray_size = 3
	vulcan.hands_per_subround = 6
	vulcan.discards_per_subround = 0
	vulcan.rerolls_per_subround = 0
	vulcan.shop_always_open = true
	vulcan.mode_config = {
		"starting_target": 5,
		"target_increment": 3,
		"win_resource": BagData.ResourceType.PENTACLES
	}
	_available_bags.append(vulcan)


func _populate_bag_cards() -> void:
	for bag in _available_bags:
		_add_bag_card(bag)


func _add_bag_card(bag: BagData) -> void:
	var card = BAG_CARD_SCENE.instantiate()
	bags_container.add_child(card)
	card.setup(bag)
	card.selected.connect(_on_bag_card_selected)
	card.play_pressed.connect(_on_bag_play_pressed)


func _on_bag_card_selected(bag: BagData) -> void:
	_selected_bag = bag
	description_label.text = "%s\n\nDice: %s" % [bag.description, bag.get_dice_summary()]


func _on_bag_play_pressed(bag: BagData) -> void:
	# Store the selected bag globally so the game can access it
	GameConfig.selected_bag = bag

	# Load appropriate game scene based on game mode
	match bag.game_mode:
		BagData.GameMode.VULCAN:
			get_tree().change_scene_to_file("res://scenes/vulcan/vulcan_game.tscn")
		_:
			# Standard and Yahtzee both use main_game
			get_tree().change_scene_to_file("res://scenes/main/main_game.tscn")


func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
