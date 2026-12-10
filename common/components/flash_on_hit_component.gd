class_name FlashOnHitComponent
extends Node
## Visual feedback: flash on taking damage and blinking during i-frames.
## The flash animates only the RGB channels of `modulate` and the blink only the
## alpha channel, so both can happen at once without clashing.

@export var target: CanvasItem
@export var flash_color: Color = Color(1.0, 0.35, 0.35)
@export var flash_time: float = 0.12
@export var blink_interval: float = 0.07
@export_range(0.0, 1.0) var blink_alpha: float = 0.25

var _flash_tween: Tween
var _blink_tween: Tween


## `color_override` with alpha > 0 replaces flash_color for this flash only.
func flash(color_override: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	if target == null:
		return
	if _flash_tween != null:
		_flash_tween.kill()
	var color: Color = color_override if color_override.a > 0.0 else flash_color
	target.modulate.r = color.r
	target.modulate.g = color.g
	target.modulate.b = color.b
	_flash_tween = create_tween().set_parallel(true)
	for channel: String in ["modulate:r", "modulate:g", "modulate:b"]:
		_flash_tween.tween_property(target, channel, 1.0, flash_time)


## Blinks for `duration` seconds (i-frames).
func start_blink(duration: float) -> void:
	if target == null:
		return
	stop_blink()
	var cycles: int = maxi(1, int(duration / (blink_interval * 2.0)))
	_blink_tween = create_tween().set_loops(cycles)
	_blink_tween.tween_property(target, "modulate:a", blink_alpha, blink_interval)
	_blink_tween.tween_property(target, "modulate:a", 1.0, blink_interval)
	_blink_tween.finished.connect(stop_blink)


func stop_blink() -> void:
	if _blink_tween != null:
		_blink_tween.kill()
		_blink_tween = null
	if target != null:
		target.modulate.a = 1.0
