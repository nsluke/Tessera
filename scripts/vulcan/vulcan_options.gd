class_name VulcanOptions
extends CanvasLayer
## Options menu for Vulcan mode

signal options_closed

@onready var score_speed_button: Button = $Panel/VBox/ScoreSpeedButton
@onready var new_run_button: Button = $Panel/VBox/NewRunButton
@onready var main_menu_button: Button = $Panel/VBox/MainMenuButton
@onready var close_button: Button = $Panel/VBox/CloseButton


func _ready() -> void:
	score_speed_button.pressed.connect(_on_score_speed_pressed)
	new_run_button.pressed.connect(_on_new_run_pressed)
	main_menu_button.pressed.connect(_on_main_menu_pressed)
	close_button.pressed.connect(_on_close_pressed)
	_update_speed_button_label()
	visible = false


func setup(_manager = null) -> void:
	# Kept for compatibility - VulcanManager is now a singleton
	pass


func open() -> void:
	if not VulcanManager.is_run_active:
		return
	_update_speed_button_label()
	visible = true


func close() -> void:
	visible = false
	options_closed.emit()


func _on_close_pressed() -> void:
	close()


func _on_score_speed_pressed() -> void:
	GameConfig.cycle_score_speed()
	_update_speed_button_label()


func _update_speed_button_label() -> void:
	var label := GameConfig.get_score_speed_label()
	score_speed_button.text = "Score Speed: %s" % label


func _on_new_run_pressed() -> void:
	VulcanManager.end_run()
	get_tree().change_scene_to_file("res://scenes/main/bag_selection.tscn")


func _on_main_menu_pressed() -> void:
	VulcanManager.end_run()
	get_tree().change_scene_to_file("res://scenes/main/main_menu.tscn")
