class_name StarIcon
extends Control
## Estrella garabateada (llena o vacía) para las pantallas de victoria y selección.

const POINTS: int = 5
const OUTER: float = 0.48
const INNER: float = 0.2

var filled: bool = false


func _init(is_filled: bool = false, icon_size: float = 56.0) -> void:
	filled = is_filled
	custom_minimum_size = Vector2(icon_size, icon_size)
	pivot_offset = Vector2(icon_size, icon_size) * 0.5


func _draw() -> void:
	var center: Vector2 = size * 0.5
	var radius: float = minf(size.x, size.y)
	var star: PackedVector2Array = PackedVector2Array()
	for i: int in POINTS * 2:
		var angle: float = -PI * 0.5 + PI * float(i) / float(POINTS)
		var rad: float = (OUTER if i % 2 == 0 else INNER) * radius
		star.append(center + Vector2(cos(angle), sin(angle)) * rad)
	var fill: Color = Color(1.0, 0.85, 0.2) if filled else Color(0.85, 0.85, 0.82)
	DoodleDraw.shape(self, star, fill, Color(0.35, 0.25, 0.05) if filled else Color(0.5, 0.5, 0.5), 2.4, 0.6, 5)
