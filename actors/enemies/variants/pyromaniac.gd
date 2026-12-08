class_name Pyromaniac
extends BaseEnemy
## Pirómano: escupe fuego en una llamarada sostenida que prende al jugador.
## Resistente al fuego, débil a explosiones (lleva un tanque a la espalda).

const TANK_COLOR: Color = Color(0.92, 0.52, 0.20)
const PILOT_MIN_HEIGHT: float = 8.0
const PILOT_GROWTH: float = 14.0


func _build_extra() -> void:
	attack_channel_time = 0.9
	attack_tick_interval = 0.07
	attack_sfx = &"flame"
	telegraph_sfx = &"flame"


func _perform_attack() -> void:
	var weapon: WeaponData = data.weapon
	if weapon == null:
		return
	var angle: float = aim_direction.angle() + deg_to_rad(weapon.spread_degrees) * randf_range(-0.5, 0.5)
	var flame: FlameShot = FlameShot.new()
	flame.setup(weapon, Vector2.from_angle(angle), weapon.damage, false)
	get_parent().add_child(flame)
	flame.global_position = muzzle_position()
	AudioManager.play_sfx(attack_sfx, -14.0, 1.0, 0.1)


func _draw_accessories(head: Vector2, neck_y: float, hip_y: float, s: float) -> void:
	# Tanque a la espalda
	DoodleDraw.ellipse(self, Vector2(-12.0, (neck_y + hip_y) * 0.5 / s) * s, Vector2(6.0, 12.0) * s, TANK_COLOR, DoodleDraw.OUTLINE_COLOR, 2.2, 0.5, 671)
	# Máscara de gas
	DoodleDraw.ellipse(self, head + Vector2(7.0, 3.0) * s, Vector2(5.0, 5.0) * s, Color(0.35, 0.4, 0.35), DoodleDraw.OUTLINE_COLOR, 2.0, 0.4, 672)


func _draw_telegraph() -> void:
	super()
	var height: float = PILOT_MIN_HEIGHT + PILOT_GROWTH * telegraph_ratio
	DoodleShapes.draw_flame(self, to_local(muzzle_position()), height, 8.0, floori(telegraph_ratio * 12.0))
