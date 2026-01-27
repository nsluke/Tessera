extends Control
## Main menu screen

@onready var play_button: Button = $VBox/PlayButton
@onready var quit_button: Button = $VBox/QuitButton
@onready var title_label: Label = $VBox/TitleLabel


func _ready() -> void:
	play_button.pressed.connect(_on_play_pressed)
	quit_button.pressed.connect(_on_quit_pressed)

	# Animate title on load
	_animate_title()


func _on_play_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main/bag_selection.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit()


func _animate_title() -> void:
	title_label.modulate.a = 0
	title_label.scale = Vector2(0.8, 0.8)
	title_label.pivot_offset = title_label.size / 2

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(title_label, "modulate:a", 1.0, 0.5)
	tween.tween_property(title_label, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
