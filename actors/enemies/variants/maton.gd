class_name Maton
extends BaseEnemy
## Matón Básico: pistola, dispara en línea recta, patrulla. Pañuelo rojo.

const BANDANA_COLOR: Color = Color(0.85, 0.15, 0.15)


func _draw_accessories(head: Vector2, _neck_y: float, _hip_y: float, s: float) -> void:
	DoodleDraw.line(self, head + Vector2(-11.0, -4.0) * s, head + Vector2(11.0, -4.0) * s, BANDANA_COLOR, 5.0, 0.3, 601)
	DoodleDraw.stroke(self, PackedVector2Array([head + Vector2(-11.0, -4.0) * s, head + Vector2(-18.0, -1.0) * s, head + Vector2(-22.0, -6.0) * s]),
			BANDANA_COLOR, 3.5, false, 0.4, 602)
