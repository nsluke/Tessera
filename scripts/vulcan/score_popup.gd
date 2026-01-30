class_name ScorePopup
extends Control
## Animated popup showing scored resource value
## Floats up from dice position with scale and fade animation

signal animation_complete

# =============================================================================
# ANIMATION TIMING (in seconds, at 1x speed)
# =============================================================================
const BASE_APPEAR_DURATION := 0.15      # Time to scale up and appear
const BASE_HOLD_DURATION := 0.3         # Time to hold at full visibility
const BASE_FLOAT_DURATION := 0.4        # Time to float upward
const BASE_FADE_DURATION := 0.2         # Time to fade out
const BASE_DELAY_BETWEEN := 0.25        # Delay before next popup starts

# =============================================================================
# ANIMATION MOVEMENT
# =============================================================================
const FLOAT_DISTANCE := 80.0            # Pixels to float upward
const START_SCALE := Vector2(0.3, 0.3)  # Initial scale (pop-in effect)
const PEAK_SCALE := Vector2(1.2, 1.2)   # Scale at peak of animation
const END_SCALE := Vector2(1.0, 1.0)    # Final scale before fade

# =============================================================================
# VISUAL SETTINGS
# =============================================================================
const SHADOW_OFFSET := Vector2(2, 2)    # Drop shadow offset
const SHADOW_COLOR := Color(0, 0, 0, 0.6)

@onready var label: Label = $Label
@onready var shadow_label: Label = $ShadowLabel

var _speed_multiplier: float = 1.0


func _ready() -> void:
	# Start invisible
	modulate.a = 0
	scale = START_SCALE


func setup(resource_icon: String, value: int, color: Color, speed_mult: float = 1.0) -> void:
	"""Configure the popup with resource info and speed setting."""
	_speed_multiplier = speed_mult

	var text := "+%d %s" % [value, resource_icon]
	label.text = text
	shadow_label.text = text

	# Apply color to main label
	label.add_theme_color_override("font_color", color)
	shadow_label.add_theme_color_override("font_color", SHADOW_COLOR)

	# Position shadow
	shadow_label.position = SHADOW_OFFSET


func play() -> void:
	"""Play the full popup animation sequence."""
	var appear_time := BASE_APPEAR_DURATION / _speed_multiplier
	var hold_time := BASE_HOLD_DURATION / _speed_multiplier
	var float_time := BASE_FLOAT_DURATION / _speed_multiplier
	var fade_time := BASE_FADE_DURATION / _speed_multiplier

	var start_pos := position
	var end_pos := position - Vector2(0, FLOAT_DISTANCE)

	var tween := create_tween()
	tween.set_parallel(false)

	# Phase 1: Pop in (scale up + fade in)
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 1.0, appear_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", PEAK_SCALE, appear_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	# Phase 2: Settle to normal scale
	tween.chain()
	tween.set_parallel(false)
	tween.tween_property(self, "scale", END_SCALE, appear_time * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

	# Phase 3: Hold
	tween.tween_interval(hold_time)

	# Phase 4: Float up + fade out
	tween.set_parallel(true)
	tween.tween_property(self, "position", end_pos, float_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "modulate:a", 0.0, fade_time).set_delay(float_time - fade_time)

	tween.finished.connect(_on_animation_finished)


func get_delay_before_next() -> float:
	"""Returns the delay before the next popup should start (in seconds)."""
	return BASE_DELAY_BETWEEN / _speed_multiplier


func _on_animation_finished() -> void:
	animation_complete.emit()
	queue_free()
