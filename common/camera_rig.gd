class_name CameraRig
extends Camera2D
## Cámara de nivel: suavizado, límites, desplazamiento hacia arriba y sacudida
## (Events.camera_shake_requested, respetando la opción "screen_shake").

const SMOOTH_SPEED: float = 7.0
const DEFAULT_OFFSET: Vector2 = Vector2(0.0, -80.0)

var _shake_strength: float = 0.0
var _shake_time: float = 0.0
var _shake_duration: float = 0.0


func _ready() -> void:
	position = DEFAULT_OFFSET
	position_smoothing_enabled = true
	position_smoothing_speed = SMOOTH_SPEED
	Events.camera_shake_requested.connect(_on_shake_requested)


func set_world_limits(left: float, right: float, top: float, bottom: float) -> void:
	limit_left = int(left)
	limit_right = int(right)
	limit_top = int(top)
	limit_bottom = int(bottom)


func _process(delta: float) -> void:
	if _shake_time > 0.0:
		_shake_time -= delta
		var ratio: float = clampf(_shake_time / maxf(_shake_duration, 0.001), 0.0, 1.0)
		offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength * ratio
	else:
		offset = Vector2.ZERO


func _on_shake_requested(strength: float, duration: float) -> void:
	if not bool(SaveSystem.get_setting("screen_shake", true)):
		return
	var current: float = _shake_strength * clampf(_shake_time / maxf(_shake_duration, 0.001), 0.0, 1.0)
	if strength >= current:
		_shake_strength = strength
		_shake_duration = duration
		_shake_time = duration
