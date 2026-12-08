class_name PaperPlane
extends BaseVehicle
## Avioneta de papel: vuelo libre en 2D (A/D, salto = subir, S = bajar) con una
## ametralladora frontal fija que dispara con "shoot". Aparcada, flota en el aire.

const STEER_DEADZONE: float = 0.1
const MAX_PITCH: float = 0.5
const PITCH_SMOOTH: float = 6.0
const HOVER_AMPLITUDE: float = 18.0
const HOVER_SPEED: float = 2.0
const GUN_LENGTH: float = 12.0
const OUTLINE: Color = Color(0.1, 0.12, 0.3)

var _pitch: float = 0.0  # Positivo = morro arriba


func turret_global() -> Vector2:
	return global_position + Vector2(0.0, -4.0)


func fire_direction() -> Vector2:
	return nose_direction()


func nose_direction() -> Vector2:
	return Vector2(float(facing) * cos(_pitch), -sin(_pitch))


func dismount_point() -> Vector2:
	return Vector2(0.0, 6.0)


func _drive(delta: float) -> void:
	var input: Vector2 = Vector2(Input.get_axis("move_left", "move_right"), Input.get_axis("jump", "crouch"))
	if absf(input.x) > STEER_DEADZONE:
		facing = 1 if input.x > 0.0 else -1
	if input.length() > STEER_DEADZONE:
		velocity = velocity.move_toward(input.limit_length(1.0) * data.max_speed, data.acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, data.friction * delta)
	_fly(delta)


func _idle(delta: float) -> void:
	var hover: Vector2 = Vector2(0.0, sin(_anim_time * HOVER_SPEED) * HOVER_AMPLITUDE)
	velocity = velocity.move_toward(hover, data.friction * delta)
	_fly(delta)


func _fly(delta: float) -> void:
	move_and_slide()
	var target_pitch: float = clampf(-velocity.y / data.max_speed, -1.0, 1.0) * MAX_PITCH
	_pitch = lerpf(_pitch, target_pitch, clampf(PITCH_SMOOTH * delta, 0.0, 1.0))


func _draw() -> void:
	if data == null:
		return
	var nose: Vector2 = nose_direction()
	draw_set_transform(Vector2.ZERO, nose.angle(), Vector2(1.0, -1.0 if facing < 0 else 1.0))
	var paper: Color = data.body_color
	DoodleDraw.shape(self, PackedVector2Array([Vector2(46, 0), Vector2(-38, -16), Vector2(-18, 0)]), paper, OUTLINE, 2.6, 0.8, 711)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(46, 0), Vector2(-18, 0), Vector2(-34, 12)]), paper.darkened(0.12), OUTLINE, 2.6, 0.8, 712)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(-38, -16), Vector2(-30, -4), Vector2(-44, -10)]), paper.darkened(0.05), OUTLINE, 2.2, 0.6, 713)
	DoodleDraw.line(self, Vector2(46.0, 0.0), Vector2(-18.0, 0.0), OUTLINE, 2.4, 0.4, 714)
	DoodleDraw.hatch_rect(self, Rect2(-28.0, 2.0, 40.0, 7.0), Color(OUTLINE, 0.3), 5.0, 1.0, 0.3, 715)
	# Ametralladora frontal con retroceso
	DoodleDraw.line(self, Vector2(40.0 - _kick, 5.0), Vector2(40.0 + GUN_LENGTH - _kick, 5.0), Color(0.3, 0.32, 0.36), 4.0, 0.3, 716)
	# Piloto
	if pilot != null:
		DoodleDraw.ellipse(self, Vector2(-6.0, -9.0), Vector2(6.0, 6.0), Color(1.0, 0.93, 0.8), OUTLINE, 2.0, 0.4, 717)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_smoke()
	_draw_prompt()
