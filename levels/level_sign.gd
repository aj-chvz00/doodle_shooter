class_name LevelSign
extends Node2D
## Cartel de papel con texto (tutorial implícito y chistes). Origen = pie del poste.

const PADDING: Vector2 = Vector2(10.0, 8.0)
const FONT_SIZE: int = 16
const LINE_HEIGHT: float = 20.0
const POST_HEIGHT: float = 34.0
const PAPER: Color = Color(1.0, 0.97, 0.75)
const INK: Color = Color(0.1, 0.12, 0.3)

var text: String = ""
var width: float = 260.0


static func create(world_position: Vector2, sign_text: String, sign_width: float = 260.0) -> LevelSign:
	var sign_node: LevelSign = LevelSign.new()
	sign_node.position = world_position
	sign_node.text = sign_text
	sign_node.width = sign_width
	return sign_node


func _ready() -> void:
	material = DoodleDraw.shared_boil_material()


func _draw() -> void:
	var lines: int = text.count("\n") + 1 + int(float(text.length()) * float(FONT_SIZE) * 0.5 / maxf(width - PADDING.x * 2.0, 1.0))
	var height: float = PADDING.y * 2.0 + float(lines) * LINE_HEIGHT
	var rect: Rect2 = Rect2(-width * 0.5, -POST_HEIGHT - height, width, height)
	DoodleDraw.line(self, Vector2.ZERO, Vector2(0.0, -POST_HEIGHT), INK, 4.0, 0.5, 31)
	DoodleDraw.shape(self, DoodleDraw.rect_points(rect), PAPER, INK, 2.6, 1.0, 32)
	draw_multiline_string(ThemeDB.fallback_font, rect.position + Vector2(PADDING.x, PADDING.y + 16.0), text,
			HORIZONTAL_ALIGNMENT_LEFT, width - PADDING.x * 2.0, FONT_SIZE, -1, INK)
