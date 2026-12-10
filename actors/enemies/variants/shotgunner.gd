class_name Shotgunner
extends BaseEnemy
## Escopetero: abanico de balas (cono) a corto alcance. Antes de disparar muestra
## los bordes del cono para que se vea por dónde pasarán las balas.

const CONE_LENGTH: float = 220.0
const HAT_COLOR: Color = Color(0.45, 0.28, 0.12)


func _build_extra() -> void:
	attack_sfx = &"shoot_heavy"


func _draw_accessories(head: Vector2, _neck_y: float, _hip_y: float, s: float) -> void:
	var brim: PackedVector2Array = DoodleDraw.ellipse_points(head + Vector2(0.0, -8.0) * s, Vector2(17.0, 4.0) * s, 14)
	DoodleDraw.shape(self, brim, HAT_COLOR, DoodleDraw.OUTLINE_COLOR, 2.2, 0.5, 621)
	var crown: PackedVector2Array = PackedVector2Array([
		head + Vector2(-9.0, -8.0) * s, head + Vector2(-7.0, -18.0) * s,
		head + Vector2(7.0, -18.0) * s, head + Vector2(9.0, -8.0) * s])
	DoodleDraw.shape(self, crown, HAT_COLOR, DoodleDraw.OUTLINE_COLOR, 2.2, 0.5, 622)


func _draw_telegraph() -> void:
	super()
	# The cone comes from the weapon's spread (weapon-only enemies have no patterns)
	var weapon: WeaponData = data.weapon
	if weapon == null:
		return
	var half: float = deg_to_rad(weapon.spread_degrees) * 0.5
	var origin: Vector2 = to_local(muzzle_position())
	var alpha: float = 0.25 + 0.5 * telegraph_ratio
	for side: float in [-1.0, 1.0]:
		var edge: Vector2 = aim_direction.rotated(half * side)
		draw_line(origin, origin + edge * CONE_LENGTH, Color(WARNING_COLOR, alpha), 2.0, true)
