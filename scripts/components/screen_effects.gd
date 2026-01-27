class_name ScreenEffects
extends CanvasLayer
## Handles screen-wide visual effects like shake and flash

@onready var flash_rect: ColorRect = $FlashRect

var _shake_tween: Tween
var _original_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	flash_rect.modulate.a = 0


func shake(intensity: float = 10.0, duration: float = 0.3) -> void:
	## Shakes the screen with given intensity and duration
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()

	_shake_tween = create_tween()
	var shake_count := int(duration / 0.05)

	for i in range(shake_count):
		var offset := Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
		# Reduce intensity over time
		var decay := 1.0 - (float(i) / shake_count)
		offset *= decay
		_shake_tween.tween_property(self, "offset", offset, 0.05)

	_shake_tween.tween_property(self, "offset", Vector2.ZERO, 0.05)


func flash(color: Color = Color.WHITE, duration: float = 0.1) -> void:
	## Flashes the screen with a color
	flash_rect.color = color
	flash_rect.modulate.a = 0.4

	var tween := create_tween()
	tween.tween_property(flash_rect, "modulate:a", 0.0, duration)


func score_effect(score: int) -> void:
	## Plays effects based on score magnitude
	if score >= 500:
		# Big score - strong shake and golden flash
		shake(15.0, 0.4)
		flash(Color(1.0, 0.9, 0.3, 1.0), 0.15)
	elif score >= 200:
		# Medium score - moderate shake
		shake(8.0, 0.25)
		flash(Color(1.0, 1.0, 1.0, 1.0), 0.1)
	elif score >= 100:
		# Small score - light shake
		shake(4.0, 0.15)
