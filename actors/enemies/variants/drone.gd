class_name Drone
extends BaseEnemy
## Dron/Volador: vuela en patrones senoidales sobre el jugador y dispara patrones
## circulares (anillo y espiral) de bullet hell. Sin gravedad.

const SWAY_X: float = 230.0
const SWAY_Y: float = 36.0
const ALTITUDE: float = 190.0
const FREQ_X: float = 1.1
const FREQ_Y: float = 2.3
const PATROL_SWAY_X: float = 140.0
const PATROL_SWAY_Y: float = 28.0
const ARRIVE_RADIUS: float = 120.0
const MIN_SPEED_FACTOR: float = 0.15
const MUZZLE_DROP: float = 10.0
const ROTOR_FPS: float = 16.0
const EYE_POS: Vector2 = Vector2(7.0, -1.0)

var _time: float = 0.0
var _spawn_y: float = 0.0


func _build_extra() -> void:
	attack_sfx = &"shoot_smg"
	_spawn_y = global_position.y


func apply_gravity(_delta: float) -> void:
	pass  # Vuela


func stop(delta: float) -> void:
	velocity = velocity.move_toward(Vector2.ZERO, FRICTION * delta)


func draws_weapon_arm() -> bool:
	return false


func muzzle_position() -> Vector2:
	return global_position + Vector2(0.0, MUZZLE_DROP)


func update_aim() -> void:
	if aim_locked or get_target() == null:
		return
	aim_direction = (target_chest() - muzzle_position()).normalized()


func patrol_move(delta: float) -> void:
	_time += delta
	var desired: Vector2 = Vector2(spawn_x + sin(_time * FREQ_X) * PATROL_SWAY_X, _spawn_y + sin(_time * FREQ_Y) * PATROL_SWAY_Y)
	_fly_to(desired, delta, 0.5)
	facing = 1 if velocity.x >= 0.0 else -1


func alert_move(delta: float, _distance: float) -> void:
	_time += delta
	var target: Player = get_target()
	if target == null:
		return
	var desired: Vector2 = target.global_position + Vector2(sin(_time * FREQ_X) * SWAY_X, -ALTITUDE + sin(_time * FREQ_Y) * SWAY_Y)
	_fly_to(desired, delta, 1.0)


func _fly_to(desired: Vector2, delta: float, speed_scale: float) -> void:
	var to_point: Vector2 = desired - global_position
	var dist: float = to_point.length()
	var speed: float = data.move_speed * speed_scale * clampf(dist / ARRIVE_RADIUS, MIN_SPEED_FACTOR, 1.0)
	var direction: Vector2 = to_point / dist if dist > 1.0 else Vector2.ZERO
	velocity = velocity.move_toward(direction * speed, ACCELERATION * delta)


func _draw_body() -> void:
	var outline: Color = DoodleDraw.OUTLINE_COLOR
	var spin: int = floori(_anim_time * ROTOR_FPS) % 2
	# Patines
	DoodleDraw.line(self, Vector2(-12.0, 11.0), Vector2(12.0, 11.0), outline, 2.4, 0.4, 651)
	# Cuerpo
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(17.0, 11.0), data.body_color, outline, 2.6, 0.8, 652)
	# Mástil y rotor (alterna dos anchos para dar sensación de giro)
	DoodleDraw.line(self, Vector2(0.0, -10.0), Vector2(0.0, -16.0), outline, 2.4, 0.3, 653)
	var half_blade: float = 22.0 if spin == 0 else 14.0
	DoodleDraw.line(self, Vector2(-half_blade, -17.0), Vector2(half_blade, -17.0), outline, 3.0, 0.5, 654)
	# Ojo (se enciende al atacar)
	var glow: float = 4.0 + (5.0 * telegraph_ratio if is_telegraphing else 0.0)
	draw_circle(EYE_POS, glow + 2.0, Color(WARNING_COLOR, 0.35 if is_telegraphing else 0.0))
	draw_circle(EYE_POS, 3.2, WARNING_COLOR)


func _draw_telegraph() -> void:
	_draw_marker(marker_text, WARNING_COLOR if floori(telegraph_ratio * 8.0) % 2 == 0 else Color(1.0, 0.6, 0.1))
