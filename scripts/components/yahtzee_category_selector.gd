class_name YahtzeeCategorySelector
extends CanvasLayer
## Modal UI for Yahtzee category selection

signal category_selected(category: YahtzeeScorecard.Category)

const CATEGORY_BUTTON_SCENE = preload("res://scenes/components/yahtzee_category_button.tscn")

@onready var panel: PanelContainer = $Panel
@onready var upper_container: VBoxContainer = $Panel/VBox/HBox/UpperSection/Categories
@onready var lower_container: VBoxContainer = $Panel/VBox/HBox/LowerSection/Categories
@onready var upper_total_label: Label = $Panel/VBox/HBox/UpperSection/TotalLabel
@onready var bonus_label: Label = $Panel/VBox/HBox/UpperSection/BonusLabel

var _category_buttons: Array = []


func _ready() -> void:
	visible = false


func open(potential_scores: Dictionary, scorecard: YahtzeeScorecard) -> void:
	_clear_buttons()
	_create_buttons(potential_scores, scorecard)
	_update_totals(scorecard)
	visible = true


func close() -> void:
	visible = false
	_clear_buttons()


func _create_buttons(potential_scores: Dictionary, scorecard: YahtzeeScorecard) -> void:
	# Upper section
	for category in YahtzeeScorecard.UPPER_CATEGORIES:
		var button := _create_button(category, potential_scores, scorecard)
		upper_container.add_child(button)
		_category_buttons.append(button)

	# Lower section
	for category in YahtzeeScorecard.LOWER_CATEGORIES:
		var button := _create_button(category, potential_scores, scorecard)
		lower_container.add_child(button)
		_category_buttons.append(button)


func _create_button(category: YahtzeeScorecard.Category, potential_scores: Dictionary, scorecard: YahtzeeScorecard) -> YahtzeeCategoryButton:
	var button := CATEGORY_BUTTON_SCENE.instantiate() as YahtzeeCategoryButton

	var is_filled := not scorecard.is_category_available(category)
	var potential_score: int = potential_scores.get(category, 0)
	var filled_score: int = scorecard.get_score(category) if is_filled else -1

	button.setup(category, potential_score, is_filled, filled_score)
	button.category_clicked.connect(_on_category_clicked)

	return button


func _clear_buttons() -> void:
	for button in _category_buttons:
		button.queue_free()
	_category_buttons.clear()


func _update_totals(scorecard: YahtzeeScorecard) -> void:
	var upper_total := scorecard.get_upper_total()
	var threshold := YahtzeeScorecard.UPPER_BONUS_THRESHOLD
	upper_total_label.text = "Upper Total: %d / %d" % [upper_total, threshold]

	var bonus := scorecard.get_upper_bonus()
	if bonus > 0:
		bonus_label.text = "Bonus: +%d" % bonus
		bonus_label.modulate = Color(0.3, 1.0, 0.3)
	else:
		var needed := threshold - upper_total
		bonus_label.text = "Need %d more for +35 bonus" % needed
		bonus_label.modulate = Color(0.7, 0.7, 0.7)


func _on_category_clicked(category: YahtzeeScorecard.Category) -> void:
	close()
	category_selected.emit(category)


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		# Don't allow closing without selecting - player must choose
		get_viewport().set_input_as_handled()
