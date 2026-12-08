class_name Sniper
extends BaseEnemy
## Francotirador: largo alcance. Telegrafía con un LÁSER de aviso que sigue al
## jugador y se fija (más grueso) justo antes de disparar, dejando tiempo para
## esquivar con el dash. Huye si el jugador se acerca.

const LOCK_RATIO: float = 0.7
const LASER_LENGTH: float = 1400.0
const LASER_THIN: float = 1.5
const LASER_THICK: float = 4.0
const LASER_COLOR: Color = Color(1.0, 0.1, 0.1)

var _laser_end: Vector2 = Vector2.ZERO


func _build_extra() -> void:
	attack_sfx = &"shoot_heavy"
	telegraph_sfx = &"laser_warn"


func on_telegraph_tick(ratio: float) -> void:
	if ratio >= LOCK_RATIO:
		aim_locked = true  # El láser deja de seguir: hora de esquivar
	var from: Vector2 = muzzle_position()
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, from + aim_direction * LASER_LENGTH, Layers.WORLD)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	_laser_end = (hit["position"] as Vector2) if not hit.is_empty() else from + aim_direction * LASER_LENGTH


func _draw_accessories(head: Vector2, _neck_y: float, _hip_y: float, s: float) -> void:
	var hood: PackedVector2Array = PackedVector2Array()
	for i: int in 11:
		var a: float = PI + PI * float(i) / 10.0
		hood.append(head + Vector2(cos(a), sin(a)) * 13.0 * s)
	DoodleDraw.shape(self, hood, Color(0.2, 0.32, 0.22), DoodleDraw.OUTLINE_COLOR, 2.4, 0.6, 611)


func _draw_telegraph() -> void:
	super()
	var width: float = LASER_THICK if aim_locked else LASER_THIN
	var alpha: float = 0.35 + 0.65 * telegraph_ratio
	draw_line(to_local(muzzle_position()), to_local(_laser_end), Color(LASER_COLOR, alpha), width, true)
