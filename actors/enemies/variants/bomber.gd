class_name Bomber
extends BaseEnemy
## Grenadier/Bomber: throws arcing grenades that explode after a moment and
## leave an explosion zone. Weak to bullets. Before throwing, it marks on the ground
## where the grenade will land (locked at 60 % of the warning so the player can dodge).

const LOCK_RATIO: float = 0.6
const FLIGHT_SPEED: float = 420.0
const MIN_FLIGHT_TIME: float = 0.6
const MAX_FLIGHT_TIME: float = 1.5
const LANDING_OFFSET: Vector2 = Vector2(0.0, -8.0)
const HELMET_COLOR: Color = Color(0.4, 0.45, 0.3)

var _landing: Vector2 = Vector2.ZERO


func _build_extra() -> void:
	attack_sfx = &"throw"
	_landing = global_position


func on_telegraph_tick(ratio: float) -> void:
	var target: Player = get_target()
	if ratio < LOCK_RATIO and target != null:
		_landing = target.global_position


func _perform_attack() -> void:
	var weapon: WeaponData = data.weapon
	if weapon == null:
		return
	var from: Vector2 = shoulder_global() + aim_direction * ARM_LENGTH
	var grenade: ThrownProjectile = ThrownProjectile.new()
	grenade.setup(weapon, _ballistic_velocity(from, _landing + LANDING_OFFSET, weapon.arc_gravity), weapon.damage, false)
	get_parent().add_child(grenade)
	grenade.global_position = from
	AudioManager.play_sfx(attack_sfx, -2.0)


## Initial velocity so the projectile reaches `to` under constant gravity.
func _ballistic_velocity(from: Vector2, to: Vector2, gravity: float) -> Vector2:
	var delta: Vector2 = to - from
	var flight_time: float = clampf(delta.length() / FLIGHT_SPEED, MIN_FLIGHT_TIME, MAX_FLIGHT_TIME)
	return Vector2(delta.x / flight_time, (delta.y - 0.5 * gravity * flight_time * flight_time) / flight_time)


func _draw_accessories(head: Vector2, _neck_y: float, _hip_y: float, s: float) -> void:
	var dome: PackedVector2Array = PackedVector2Array()
	for i: int in 11:
		var a: float = PI + PI * float(i) / 10.0
		dome.append(head + Vector2(cos(a), sin(a)) * 12.5 * s)
	DoodleDraw.shape(self, dome, HELMET_COLOR, DoodleDraw.OUTLINE_COLOR, 2.4, 0.6, 641)


func _draw_telegraph() -> void:
	super()
	var radius: float = data.weapon.explosion_radius if data.weapon != null else 90.0
	var center: Vector2 = to_local(_landing)
	var alpha: float = 0.3 + 0.5 * telegraph_ratio
	draw_circle(center, radius, Color(WARNING_COLOR, 0.08))
	draw_arc(center, radius, 0.0, TAU, 32, Color(WARNING_COLOR, alpha), 3.0, true)
