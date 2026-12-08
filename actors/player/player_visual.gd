class_name PlayerVisual
extends Node2D
## Dibujo procedural del jugador (cabeza, torso, piernas, accesorio de la skin).
## Origen = pies. Se redibuja solo cuando cambia el fotograma de animación (8 fps)
## o la pose, para el efecto "animado a mano".

const HEAD_RADIUS: float = 11.0
const STAND_HEAD_Y: float = -44.0
const CROUCH_HEAD_Y: float = -27.0
const STAND_HIP_Y: float = -17.0
const CROUCH_HIP_Y: float = -11.0
const NECK_OFFSET: float = 10.0
const TORSO_HALF_WIDTH: float = 9.0
const LEG_STRIDE: float = 12.0
const LEG_LIFT: float = 6.0
const LEG_WIDTH: float = 3.5
const LINE_WIDTH: float = 2.6
const ANIM_FPS: float = 8.0
const RUN_FRAMES: int = 4
const SEED_BASE: int = 101
const MOVING_SPEED_THRESHOLD: float = 20.0
const TIE_LENGTH: float = 15.0
const HEAD_COLOR: Color = Color(1.0, 0.93, 0.80)
const SPEED_LINE_COUNT: int = 3

var skin: SkinData
var moving: bool = false
var crouching: bool = false
var airborne: bool = false
var vertical_velocity: float = 0.0
var dashing: bool = false

var _anim_time: float = 0.0
var _last_key: int = -1


func apply_skin(new_skin: SkinData) -> void:
	skin = new_skin
	queue_redraw()


func set_pose(is_moving: bool, is_crouching: bool, is_airborne: bool, vy: float, is_dashing: bool) -> void:
	moving = is_moving
	crouching = is_crouching
	airborne = is_airborne
	vertical_velocity = vy
	dashing = is_dashing


func _process(delta: float) -> void:
	_anim_time += delta
	var key: int = _pose_key()
	if key != _last_key:
		_last_key = key
		queue_redraw()


func _run_frame() -> int:
	if (moving and not airborne) or dashing:
		return floori(_anim_time * ANIM_FPS) % RUN_FRAMES
	return 0


func _pose_key() -> int:
	return _run_frame() | (int(moving) << 2) | (int(crouching) << 3) | (int(airborne) << 4) \
			| (int(vertical_velocity > 0.0) << 5) | (int(dashing) << 6)


func _draw() -> void:
	var s: SkinData = skin if skin != null else SkinData.new()
	var outline: Color = s.outline_color
	var head_y: float = CROUCH_HEAD_Y if crouching else STAND_HEAD_Y
	var hip_y: float = CROUCH_HIP_Y if crouching else STAND_HIP_Y
	if dashing:
		_draw_speed_lines(outline)
	_draw_legs(hip_y, _run_frame(), outline)
	# Torso
	var neck_y: float = head_y + NECK_OFFSET
	var w: float = TORSO_HALF_WIDTH
	var torso: PackedVector2Array = PackedVector2Array([
		Vector2(-w, neck_y), Vector2(w, neck_y), Vector2(w - 1.0, hip_y), Vector2(-(w - 1.0), hip_y)])
	DoodleDraw.shape(self, torso, s.body_color, outline, LINE_WIDTH, 1.0, SEED_BASE)
	DoodleDraw.hatch_rect(self, Rect2(Vector2(-w + 2.0, neck_y + 3.0), Vector2(6.0, maxf(hip_y - neck_y - 5.0, 1.0))),
			Color(outline, 0.4), 5.0, 1.0, 0.4, SEED_BASE + 2)
	if s.hat_kind == &"hat_tie":
		var tie_len: float = minf(TIE_LENGTH, hip_y - neck_y - 1.0)
		var tie: PackedVector2Array = PackedVector2Array([
			Vector2(-2.5, neck_y), Vector2(2.5, neck_y), Vector2(3.5, neck_y + tie_len * 0.6),
			Vector2(0.0, neck_y + tie_len), Vector2(-3.5, neck_y + tie_len * 0.6)])
		DoodleDraw.shape(self, tie, s.accent_color, outline, 1.6, 0.3, SEED_BASE + 3)
	# Cabeza y cara (mira a +X; el flip lo hace la escala del nodo)
	var head: Vector2 = Vector2(0.0, head_y)
	DoodleDraw.ellipse(self, head, Vector2(HEAD_RADIUS, HEAD_RADIUS), HEAD_COLOR, outline, LINE_WIDTH, 0.9, SEED_BASE + 5)
	draw_circle(head + Vector2(3.5, -2.0), 1.8, outline)
	draw_circle(head + Vector2(8.0, -2.0), 1.8, outline)
	DoodleDraw.stroke(self, PackedVector2Array([head + Vector2(4.0, 5.0), head + Vector2(8.0, 4.5)]), outline, 1.8, false, 0.4, SEED_BASE + 9)
	DoodleShapes.draw_hat(self, s.hat_kind, head, HEAD_RADIUS, s)


func _draw_legs(hip_y: float, frame: int, outline: Color) -> void:
	var hip: Vector2 = Vector2(0.0, hip_y)
	var feet: Array[Vector2] = []
	if crouching:
		feet = [Vector2(-9.0, 0.0), Vector2(9.0, 0.0)]
	elif airborne:
		var tuck: float = -6.0 if vertical_velocity < 0.0 else -2.0
		feet = [Vector2(-5.0, tuck), Vector2(8.0, tuck + 3.0)]
	elif moving:
		var phase: float = float(frame) * TAU / float(RUN_FRAMES)
		feet = [
			Vector2(sin(phase) * LEG_STRIDE, -maxf(0.0, cos(phase)) * LEG_LIFT),
			Vector2(sin(phase + PI) * LEG_STRIDE, -maxf(0.0, cos(phase + PI)) * LEG_LIFT)]
	else:
		feet = [Vector2(-6.0, 0.0), Vector2(6.0, 0.0)]
	for i: int in feet.size():
		var foot: Vector2 = feet[i]
		var knee_push: float = signf(foot.x) * 6.0 if crouching else 4.0
		var knee: Vector2 = hip.lerp(foot, 0.5) + Vector2(knee_push, 0.0)
		DoodleDraw.stroke(self, PackedVector2Array([hip, knee, foot, foot + Vector2(5.0, 0.0)]),
				outline, LEG_WIDTH, false, 0.8, SEED_BASE + 20 + i)


func _draw_speed_lines(outline: Color) -> void:
	for i: int in SPEED_LINE_COUNT:
		var y: float = -38.0 + 11.0 * float(i)
		DoodleDraw.line(self, Vector2(-18.0, y), Vector2(-52.0 - 6.0 * float(i), y), Color(outline, 0.6), 2.0, 0.6, SEED_BASE + 40 + i)
