class_name Level_1_6
extends BaseLevel
## Nivel 1-6: sala del jefe final "Anton Chigurr". Arena cerrada con plataformas para
## esquivar la lluvia de balas. Al derrotarlo aparece el maletín (meta).

const ARENA_SPAWN_X: float = 260.0
const BOSS_X: float = 1800.0
const GOAL_X: float = 1100.0
const GOAL_DELAY: float = 2.5

var _boss: BaseBoss


func _parallax_style() -> StringName:
	return &"alley"


func _build_level() -> void:
	respawn_point = Vector2(ARENA_SPAWN_X, GROUND_Y)
	goal_x = BOSS_X  # El medidor de progreso marca el camino hasta el jefe
	add_ground(0.0, level_data.length_px, Color(0.78, 0.74, 0.68))
	add_sign(380.0, "SALA DEL JEFE.\nCuando salga la moneda: esquiva.", "SALA DEL JEFE.\nCuando salga la moneda: esquiva.")
	add_platform(560.0, 470.0, 220.0)
	add_platform(1000.0, 390.0, 240.0)
	add_platform(1440.0, 470.0, 220.0)
	add_powerup(&"shield", 450.0)
	add_powerup(&"damage", 1000.0, 330.0)
	add_item(&"health", 700.0)
	add_item(&"ammo", 900.0)
	add_item(&"health", 1300.0)
	_boss = add_boss(&"anton_chigurr", BOSS_X)
	Events.boss_defeated.connect(_on_boss_defeated)


func _on_boss_defeated() -> void:
	get_tree().create_timer(GOAL_DELAY).timeout.connect(_spawn_goal)


func _spawn_goal() -> void:
	add_sign(GOAL_X - 160.0, "¡La moneda cayó de tu lado!\nCoge el maletín.", "¡La moneda cayó de tu lado!\nCoge el maletín.")
	add_goal(GOAL_X, "MALETÍN")
