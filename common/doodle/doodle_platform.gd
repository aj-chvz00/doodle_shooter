class_name DoodlePlatform
extends StaticBody2D
## Bloque sólido dibujado a mano (suelo, plataformas, paredes). Origen = esquina
## superior izquierda. Colisiona en la capa "world".

const OUTLINE_WIDTH: float = 3.0
const OUTLINE_JITTER: float = 1.6
const HATCH_SPACING: float = 9.0
const HATCH_MAX_HEIGHT: float = 40.0
const HATCH_MARGIN: float = 6.0
const BOIL_AMPLITUDE: float = 0.8

@export var size: Vector2 = Vector2(200.0, 32.0)
@export var fill_color: Color = Color(0.78, 0.86, 0.72)
@export var outline_color: Color = Color(0.1, 0.12, 0.2)

var _seed: int = 0


## Crea una plataforma con la posición/tamaño de `rect`.
static func create(rect: Rect2, color: Color = Color(0.78, 0.86, 0.72)) -> DoodlePlatform:
	var platform: DoodlePlatform = DoodlePlatform.new()
	platform.position = rect.position
	platform.size = rect.size
	platform.fill_color = color
	return platform


func _ready() -> void:
	collision_layer = Layers.WORLD
	collision_mask = 0
	_seed = int(position.x * 31.0 + position.y * 17.0)
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = size
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	collider.position = size * 0.5
	add_child(collider)
	material = DoodleDraw.make_boil_material(BOIL_AMPLITUDE)
	queue_redraw()


func _draw() -> void:
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(Vector2.ZERO, size)), fill_color,
			outline_color, OUTLINE_WIDTH, OUTLINE_JITTER, _seed)
	var hatch_height: float = minf(size.y - HATCH_MARGIN * 2.0, HATCH_MAX_HEIGHT)
	if hatch_height > 4.0 and size.x > HATCH_MARGIN * 2.0:
		var area: Rect2 = Rect2(Vector2(HATCH_MARGIN, HATCH_MARGIN), Vector2(size.x - HATCH_MARGIN * 2.0, hatch_height))
		DoodleDraw.hatch_rect(self, area, Color(outline_color, 0.35), HATCH_SPACING, 1.1, 0.6, _seed)
