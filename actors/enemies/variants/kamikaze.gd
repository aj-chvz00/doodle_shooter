class_name Kamikaze
extends BaseEnemy
## Kamikaze: runs at the player and explodes. Flashes and a warning sounds before
## detonating; the explosion is area-based (dodge by backing away or dashing).

const BLAST_RADIUS: float = 100.0
const BLAST_DAMAGE: int = 2 * Balance.HEART_HP
const BLAST_HEIGHT: float = 24.0
const FLASH_STEPS: float = 10.0
const FLASH_COLOR: Color = Color(1.0, 0.4, 0.4)
const DYNAMITE_COLOR: Color = Color(0.85, 0.15, 0.15)


func _build_extra() -> void:
	marker_text = "!!!"
	telegraph_sfx = &"laser_warn"


func alert_move(delta: float, _distance: float) -> void:
	var direction: float = float(facing)
	if has_ground_ahead(facing):
		walk(direction, 1.0, delta)
	else:
		stop(delta)


func on_telegraph_tick(ratio: float) -> void:
	modulate = FLASH_COLOR if floori(ratio * FLASH_STEPS) % 2 == 0 else Color.WHITE


func on_attack_end() -> void:
	super()
	modulate = Color.WHITE


func _perform_attack() -> void:
	Explosion.spawn(get_parent(), global_position + Vector2(0.0, -BLAST_HEIGHT), BLAST_RADIUS, BLAST_DAMAGE, false)
	health.take_damage(health.max_health)  # Self-destructs (triggers the death state)


func _draw_accessories(_head: Vector2, neck_y: float, hip_y: float, s: float) -> void:
	# Dynamite vest
	for i: int in 3:
		var x: float = (-6.0 + 6.0 * float(i)) * s
		var stick: PackedVector2Array = DoodleDraw.rect_points(Rect2(Vector2(x - 2.0 * s, neck_y + 3.0 * s), Vector2(4.0, (hip_y - neck_y) - 6.0 * s)))
		DoodleDraw.shape(self, stick, DYNAMITE_COLOR, DoodleDraw.OUTLINE_COLOR, 1.6, 0.3, 661 + i)
	DoodleDraw.line(self, Vector2(0.0, neck_y + 3.0 * s), Vector2(5.0 * s, neck_y - 2.0 * s), DoodleDraw.OUTLINE_COLOR, 1.8, 0.3, 664)
