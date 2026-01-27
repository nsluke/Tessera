class_name ScoringDisplay
extends CanvasLayer
## Animated scoring breakdown display

signal animation_completed

@onready var panel: PanelContainer = $Panel
@onready var hand_name_label: Label = $Panel/VBox/HandNameLabel
@onready var breakdown_container: VBoxContainer = $Panel/VBox/BreakdownContainer
@onready var sum_label: Label = $Panel/VBox/BreakdownContainer/SumLabel
@onready var lowest_label: Label = $Panel/VBox/BreakdownContainer/LowestLabel
@onready var base_label: Label = $Panel/VBox/BreakdownContainer/BaseLabel
@onready var mult_label: Label = $Panel/VBox/BreakdownContainer/MultLabel
@onready var bonus_label: Label = $Panel/VBox/BreakdownContainer/BonusLabel
@onready var total_label: Label = $Panel/VBox/TotalLabel
@onready var score_popup: Label = $ScorePopup

const STEP_DELAY: float = 0.4
const FLASH_DURATION: float = 0.15

var _tween: Tween


func _ready() -> void:
	visible = false
	_reset_labels()


func _reset_labels() -> void:
	hand_name_label.text = ""
	hand_name_label.modulate.a = 0
	sum_label.text = ""
	sum_label.modulate.a = 0
	lowest_label.text = ""
	lowest_label.modulate.a = 0
	base_label.text = ""
	base_label.modulate.a = 0
	mult_label.text = ""
	mult_label.modulate.a = 0
	bonus_label.text = ""
	bonus_label.modulate.a = 0
	total_label.text = ""
	total_label.modulate.a = 0
	score_popup.text = ""
	score_popup.modulate.a = 0
	score_popup.scale = Vector2.ONE


func play_scoring_sequence(result: Dictionary, dice: Array[Die]) -> void:
	visible = true
	panel.modulate.a = 1.0  # Reset panel alpha (faded out at end of previous sequence)
	_reset_labels()

	if _tween and _tween.is_valid():
		_tween.kill()

	_tween = create_tween()

	# Check for Yahtzee mode (simpler display)
	if result.get("is_yahtzee", false):
		_play_yahtzee_sequence(result, dice)
		return

	var score: int = result.get("score", 0)
	var hand_name: String = result.get("hand_name", "")
	var base: int = result.get("base", 0)
	var mult: int = result.get("mult", 0)
	var bonus: int = result.get("bonus", 0)
	var lowest: int = result.get("lowest", 0)
	var sum_total: int = result.get("sum", 0)

	# Calculate actual sum from base + lowest
	var actual_sum: int = base + lowest

	# Step 1: Show hand name with fanfare
	_tween.tween_callback(_show_hand_name.bind(hand_name))
	_tween.tween_interval(0.6)

	# Step 2: Highlight and sum all dice
	_tween.tween_callback(_highlight_dice_for_sum.bind(dice))
	_tween.tween_interval(0.3)
	_tween.tween_callback(_show_sum.bind(actual_sum))
	_tween.tween_interval(STEP_DELAY)

	# Step 3: Highlight lowest die
	_tween.tween_callback(_highlight_lowest_die.bind(dice, lowest))
	_tween.tween_interval(0.3)
	_tween.tween_callback(_show_lowest.bind(lowest))
	_tween.tween_interval(STEP_DELAY)

	# Step 4: Show base calculation
	_tween.tween_callback(_show_base.bind(actual_sum, lowest, base))
	_tween.tween_interval(STEP_DELAY)

	# Step 5: Show multiplier with bonus
	_tween.tween_callback(_show_multiplier.bind(lowest, bonus, mult))
	_tween.tween_interval(STEP_DELAY)

	# Step 6: Show final score with big animation
	_tween.tween_callback(_show_total.bind(base, mult, score))
	_tween.tween_interval(0.3)
	_tween.tween_callback(_play_score_popup.bind(score))
	_tween.tween_interval(0.8)

	# Step 7: Play dice score animations (staggered)
	_tween.tween_callback(_animate_dice_scoring.bind(dice))
	_tween.tween_interval(1.0)

	# Complete
	_tween.tween_callback(_on_sequence_complete)


func _play_yahtzee_sequence(result: Dictionary, dice: Array[Die]) -> void:
	## Simplified scoring display for Yahtzee mode
	var score: int = result.get("score", 0)
	var category_name: String = result.get("category_name", "")

	# Step 1: Show category name with fanfare
	_tween.tween_callback(_show_hand_name.bind(category_name))
	_tween.tween_interval(0.6)

	# Step 2: Highlight all dice
	_tween.tween_callback(_highlight_dice_for_sum.bind(dice))
	_tween.tween_interval(0.3)

	# Step 3: Show score directly (no breakdown)
	_tween.tween_callback(_show_yahtzee_score.bind(score))
	_tween.tween_interval(0.3)
	_tween.tween_callback(_play_score_popup.bind(score))
	_tween.tween_interval(0.8)

	# Step 4: Play dice score animations (staggered)
	_tween.tween_callback(_animate_dice_scoring.bind(dice))
	_tween.tween_interval(1.0)

	# Complete
	_tween.tween_callback(_on_sequence_complete)


func _show_yahtzee_score(score: int) -> void:
	total_label.text = "+%d" % score
	total_label.modulate.a = 0
	total_label.scale = Vector2(0.8, 0.8)
	total_label.pivot_offset = total_label.size / 2

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(total_label, "modulate:a", 1.0, 0.15)
	tween.tween_property(total_label, "scale", Vector2(1.1, 1.1), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(total_label, "scale", Vector2.ONE, 0.1)


func _show_hand_name(hand_name: String) -> void:
	hand_name_label.text = hand_name.to_upper() + "!"
	hand_name_label.modulate.a = 0
	hand_name_label.scale = Vector2(0.5, 0.5)
	hand_name_label.pivot_offset = hand_name_label.size / 2

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(hand_name_label, "modulate:a", 1.0, 0.2)
	tween.tween_property(hand_name_label, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(hand_name_label, "scale", Vector2.ONE, 0.15)


func _highlight_dice_for_sum(dice: Array[Die]) -> void:
	for i in range(dice.size()):
		var die := dice[i]
		var tween := create_tween()
		tween.tween_interval(i * 0.05)
		tween.tween_callback(die.play_highlight_animation.bind(false))


func _highlight_lowest_die(dice: Array[Die], lowest_value: int) -> void:
	for die in dice:
		if die.current_value == lowest_value:
			die.play_highlight_animation(true)
			break


func _show_sum(sum_total: int) -> void:
	sum_label.text = "Sum: %d" % sum_total
	_animate_label_in(sum_label)


func _show_lowest(lowest: int) -> void:
	lowest_label.text = "Lowest: %d" % lowest
	_animate_label_in(lowest_label)


func _show_base(sum_total: int, lowest: int, base: int) -> void:
	base_label.text = "Base: %d - %d = %d" % [sum_total, lowest, base]
	_animate_label_in(base_label)


func _show_multiplier(lowest: int, bonus: int, mult: int) -> void:
	if bonus > 0:
		mult_label.text = "Mult: %d + %d = %d" % [lowest, bonus, mult]
		bonus_label.text = "(+%d from hand bonus)" % bonus
		_animate_label_in(bonus_label)
	else:
		mult_label.text = "Mult: %d" % mult
	_animate_label_in(mult_label)


func _show_total(base: int, mult: int, score: int) -> void:
	total_label.text = "%d x %d = %d" % [base, mult, score]
	total_label.modulate.a = 0
	total_label.scale = Vector2(0.8, 0.8)
	total_label.pivot_offset = total_label.size / 2

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(total_label, "modulate:a", 1.0, 0.15)
	tween.tween_property(total_label, "scale", Vector2(1.1, 1.1), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(total_label, "scale", Vector2.ONE, 0.1)


func _play_score_popup(score: int) -> void:
	score_popup.text = "+%d" % score
	score_popup.modulate = Color(1.0, 0.9, 0.3, 0.0)
	score_popup.scale = Vector2(0.5, 0.5)
	score_popup.position = Vector2(get_viewport().size.x / 2, get_viewport().size.y / 2 + 50)
	score_popup.pivot_offset = score_popup.size / 2

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(score_popup, "modulate:a", 1.0, 0.1)
	tween.tween_property(score_popup, "scale", Vector2(1.5, 1.5), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(score_popup, "position:y", score_popup.position.y - 80, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.chain().tween_property(score_popup, "modulate:a", 0.0, 0.3)


func _animate_label_in(label: Label) -> void:
	label.modulate.a = 0
	label.position.x += 20

	var original_x := label.position.x - 20
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "modulate:a", 1.0, 0.2)
	tween.tween_property(label, "position:x", original_x, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _animate_dice_scoring(dice: Array[Die]) -> void:
	for i in range(dice.size()):
		dice[i].play_score_animation(i * 0.08)


func _on_sequence_complete() -> void:
	# Fade out the panel
	var tween := create_tween()
	tween.tween_property(panel, "modulate:a", 0.0, 0.3)
	tween.tween_callback(func(): visible = false)
	tween.tween_callback(func(): animation_completed.emit())


func skip_to_end() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	visible = false
	animation_completed.emit()
