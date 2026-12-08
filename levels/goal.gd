class_name Goal
extends Node2D
## Meta del nivel: un maletín brillante sobre un pedestal. Detecta al jugador por
## posición (también cuando va en vehículo) y avisa con `reached`.

signal reached

const HALF_WIDTH: float = 90.0
const HEIGHT: float = 420.0
const RAY_COUNT: int = 12
const ANIM_FPS: float = 8.0
const OUTLINE: Color = Color(0.1, 0.12, 0.3)

var label_text: String = "META"

var _player: Player
var _done: bool = false
var _last_step: int = -1


static func create(world_position: Vector2, text: String = "META") -> Goal:
	var goal: Goal = Goal.new()
	goal.position = world_position
	goal.label_text = text
	return goal


func _ready() -> void:
	material = DoodleDraw.shared_boil_material()


func _physics_process(_delta: float) -> void:
	if _done:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
	if _player != null and not _player.is_dead \
			and absf(_player.global_position.x - global_position.x) < HALF_WIDTH \
			and _player.global_position.y > global_position.y - HEIGHT:
		_done = true
		reached.emit()


func _process(_delta: float) -> void:
	var step: int = floori(float(Time.get_ticks_msec()) / 1000.0 * ANIM_FPS)
	if step != _last_step:
		_last_step = step
		queue_redraw()


func _draw() -> void:
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(-40.0, -24.0, 80.0, 24.0)), Color(0.75, 0.7, 0.6), OUTLINE, 3.0, 1.0, 21)
	# Rayos de brillo
	for i: int in RAY_COUNT:
		var angle: float = TAU * float(i) / float(RAY_COUNT) + float(_last_step) * 0.15
		var length: float = 46.0 + 14.0 * float((i + _last_step) % 3)
		draw_line(Vector2(0.0, -52.0) + Vector2.from_angle(angle) * 30.0, Vector2(0.0, -52.0) + Vector2.from_angle(angle) * length,
				Color(1.0, 0.9, 0.3, 0.8), 3.0, true)
	# Maletín
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(-24.0, -64.0, 48.0, 32.0)), Color(0.45, 0.3, 0.2), OUTLINE, 3.0, 0.8, 22)
	DoodleDraw.stroke(self, PackedVector2Array([Vector2(-8.0, -64.0), Vector2(-8.0, -72.0), Vector2(8.0, -72.0), Vector2(8.0, -64.0)]), OUTLINE, 3.0, false, 0.4, 23)
	DoodleDraw.line(self, Vector2(-24.0, -48.0), Vector2(24.0, -48.0), OUTLINE, 2.0, 0.4, 24)
	draw_circle(Vector2(0.0, -48.0), 4.0, Color(1.0, 0.9, 0.3))
	draw_string(ThemeDB.fallback_font, Vector2(-80.0, -92.0), label_text, HORIZONTAL_ALIGNMENT_CENTER, 160.0, 22, OUTLINE)
