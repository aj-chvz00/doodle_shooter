class_name DoodleParallax
extends Node2D
## Capa de fondo con parallax hecha a mano. `scroll_scale` 0 = fija a la pantalla,
## 1 = se mueve con el mundo. Estilos: "alley" (edificios de ladrillo) y
## "highway" (ciudad lejana, farolas y vallas publicitarias).
## El contenido se dibuja desde x = START_X hasta `span`.

const START_X: float = -900.0
const WINDOW_SIZE: Vector2 = Vector2(10.0, 14.0)
const WINDOW_SPACING: Vector2 = Vector2(22.0, 30.0)
const WINDOW_COLOR: Color = Color(1.0, 0.95, 0.7, 0.8)
const OUTLINE_ALPHA: float = 0.35
const POLE_SPACING: float = 520.0
const BILLBOARD_TEXTS: PackedStringArray = ["ROYAL CON PEPINO", "BURGER BOLIGRAFO", "TWIST & SHOUT (NO)", "MALETINES S.A."]

@export var scroll_scale: float = 0.3
@export var style: StringName = &"alley"
@export var tint: Color = Color(0.72, 0.78, 0.88)
@export var span: float = 6000.0
@export var base_y: float = 600.0
@export var seed_value: int = 1

var follow: Camera2D


func _ready() -> void:
	queue_redraw()


func _process(_delta: float) -> void:
	if follow != null:
		position.x = follow.get_screen_center_position().x * (1.0 - scroll_scale)


func _draw() -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	_draw_buildings(rng)
	if style == &"highway":
		_draw_poles(rng)


func _draw_buildings(rng: RandomNumberGenerator) -> void:
	var ink: Color = Color(0.1, 0.12, 0.3, OUTLINE_ALPHA)
	var x: float = START_X
	while x < span:
		var width: float = rng.randf_range(90.0, 200.0)
		var height: float = rng.randf_range(160.0, 420.0)
		var shade: float = rng.randf_range(-0.06, 0.06)
		var color: Color = tint.lightened(shade) if shade > 0.0 else tint.darkened(-shade)
		var rect: Rect2 = Rect2(x, base_y - height, width, height + 200.0)
		DoodleDraw.shape(self, DoodleDraw.rect_points(rect), color, ink, 2.4, 1.4, int(x) + seed_value)
		var wy: float = rect.position.y + 24.0
		while wy < base_y - 20.0:
			var wx: float = rect.position.x + 16.0
			while wx < rect.end.x - 20.0:
				if rng.randf() < 0.6:
					draw_rect(Rect2(wx, wy, WINDOW_SIZE.x, WINDOW_SIZE.y), WINDOW_COLOR)
				wx += WINDOW_SPACING.x
			wy += WINDOW_SPACING.y
		x += width + rng.randf_range(10.0, 50.0)


func _draw_poles(rng: RandomNumberGenerator) -> void:
	var ink: Color = Color(0.1, 0.12, 0.3, 0.6)
	var x: float = START_X + 200.0
	var index: int = 0
	while x < span:
		if index % 3 == 2:
			var text: String = BILLBOARD_TEXTS[rng.randi() % BILLBOARD_TEXTS.size()]
			DoodleDraw.line(self, Vector2(x - 50.0, base_y), Vector2(x - 50.0, base_y - 200.0), ink, 4.0, 0.6, index)
			DoodleDraw.line(self, Vector2(x + 50.0, base_y), Vector2(x + 50.0, base_y - 200.0), ink, 4.0, 0.6, index + 1)
			var board: Rect2 = Rect2(x - 90.0, base_y - 290.0, 180.0, 90.0)
			DoodleDraw.shape(self, DoodleDraw.rect_points(board), Color(1.0, 0.96, 0.8), ink, 3.0, 1.2, index + 2)
			draw_string(ThemeDB.fallback_font, board.position + Vector2(8.0, 50.0), text, HORIZONTAL_ALIGNMENT_CENTER, board.size.x - 16.0, 16, Color(0.4, 0.1, 0.1))
		else:
			DoodleDraw.line(self, Vector2(x, base_y), Vector2(x, base_y - 190.0), ink, 4.0, 0.6, index)
			DoodleDraw.stroke(self, PackedVector2Array([Vector2(x, base_y - 190.0), Vector2(x + 40.0, base_y - 200.0), Vector2(x + 48.0, base_y - 190.0)]), ink, 3.0, false, 0.5, index + 3)
			draw_circle(Vector2(x + 48.0, base_y - 186.0), 6.0, Color(1.0, 0.95, 0.5, 0.9))
		x += POLE_SPACING
		index += 1
