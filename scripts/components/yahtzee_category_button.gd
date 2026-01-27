class_name YahtzeeCategoryButton
extends PanelContainer
## Individual category button showing name and score

signal category_clicked(category: YahtzeeScorecard.Category)

@onready var name_label: Label = $HBox/NameLabel
@onready var score_label: Label = $HBox/ScoreLabel
@onready var button: Button = $Button

var category: YahtzeeScorecard.Category
var potential_score: int = 0
var is_filled: bool = false


func _ready() -> void:
	button.pressed.connect(_on_button_pressed)


func setup(cat: YahtzeeScorecard.Category, score: int, filled: bool, filled_score: int = -1) -> void:
	category = cat
	potential_score = score
	is_filled = filled

	name_label.text = YahtzeeScorecard.get_category_name(category)

	if is_filled:
		score_label.text = str(filled_score) if filled_score >= 0 else "0"
		button.disabled = true
		modulate = Color(0.5, 0.5, 0.5)
	else:
		score_label.text = str(potential_score)
		button.disabled = false
		modulate = Color.WHITE


func _on_button_pressed() -> void:
	if not is_filled:
		category_clicked.emit(category)
