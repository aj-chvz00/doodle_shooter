class_name PowerupIcons
extends RefCounted
## Iconos doodle de los powerups (insignia redonda + símbolo). Los usan los pickups
## y el HUD. `kind` = PowerupData.icon_kind.

const INK: Color = Color(0.1, 0.1, 0.15)
const STAR_POINTS: int = 5


static func draw(ci: CanvasItem, kind: StringName, center: Vector2, radius: float, color: Color, seed_value: int = 1) -> void:
	DoodleDraw.ellipse(ci, center, Vector2(radius, radius), color.lightened(0.25), INK, 2.4, 0.8, seed_value)
	var r: float = radius
	match kind:
		&"shield":
			var shield: PackedVector2Array = PackedVector2Array([
				center + Vector2(0.0, -0.6) * r, center + Vector2(0.5, -0.4) * r, center + Vector2(0.45, 0.1) * r,
				center + Vector2(0.0, 0.65) * r, center + Vector2(-0.45, 0.1) * r, center + Vector2(-0.5, -0.4) * r])
			DoodleDraw.shape(ci, shield, Color.WHITE, INK, 2.0, 0.4, seed_value + 1)
		&"fire_rate":
			DoodleDraw.stroke(ci, PackedVector2Array([center + Vector2(-0.5, -0.4) * r, center + Vector2(-0.05, 0.0) * r, center + Vector2(-0.5, 0.4) * r]), INK, 3.0, false, 0.3, seed_value + 1)
			DoodleDraw.stroke(ci, PackedVector2Array([center + Vector2(0.0, -0.4) * r, center + Vector2(0.45, 0.0) * r, center + Vector2(0.0, 0.4) * r]), INK, 3.0, false, 0.3, seed_value + 2)
		&"damage":
			ci.draw_string(ThemeDB.fallback_font, center + Vector2(-0.55, 0.3) * r, "x2", HORIZONTAL_ALIGNMENT_CENTER, r * 1.1, int(r * 1.0), INK)
		&"speed":
			var bolt: PackedVector2Array = PackedVector2Array([
				center + Vector2(0.1, -0.7) * r, center + Vector2(-0.35, 0.1) * r, center + Vector2(0.0, 0.1) * r,
				center + Vector2(-0.1, 0.7) * r, center + Vector2(0.4, -0.15) * r, center + Vector2(0.05, -0.15) * r])
			DoodleDraw.shape(ci, bolt, Color(1.0, 0.9, 0.2), INK, 2.0, 0.3, seed_value + 1)
		&"magnet":
			var arc: PackedVector2Array = PackedVector2Array()
			for i: int in 9:
				var a: float = PI * float(i) / 8.0
				arc.append(center + Vector2(cos(a) * 0.42, sin(a) * 0.42 - 0.05) * r)
			DoodleDraw.stroke(ci, arc, Color(0.85, 0.15, 0.15), 5.0, false, 0.3, seed_value + 1)
			DoodleDraw.line(ci, center + Vector2(-0.42, -0.05) * r, center + Vector2(-0.42, -0.5) * r, Color(0.85, 0.15, 0.15), 5.0, 0.2, seed_value + 2)
			DoodleDraw.line(ci, center + Vector2(0.42, -0.05) * r, center + Vector2(0.42, -0.5) * r, Color(0.85, 0.15, 0.15), 5.0, 0.2, seed_value + 3)
			DoodleDraw.line(ci, center + Vector2(-0.42, -0.5) * r, center + Vector2(-0.42, -0.62) * r, Color.WHITE, 5.0, 0.2, seed_value + 4)
			DoodleDraw.line(ci, center + Vector2(0.42, -0.5) * r, center + Vector2(0.42, -0.62) * r, Color.WHITE, 5.0, 0.2, seed_value + 5)
		&"infinite":
			DoodleDraw.ellipse(ci, center + Vector2(-0.3, 0.0) * r, Vector2(0.3, 0.24) * r, Color(0, 0, 0, 0), INK, 2.6, 0.3, seed_value + 1)
			DoodleDraw.ellipse(ci, center + Vector2(0.3, 0.0) * r, Vector2(0.3, 0.24) * r, Color(0, 0, 0, 0), INK, 2.6, 0.3, seed_value + 2)
		&"slow_time":
			DoodleDraw.ellipse(ci, center, Vector2(0.6, 0.6) * r, Color.WHITE, INK, 2.2, 0.4, seed_value + 1)
			DoodleDraw.line(ci, center, center + Vector2(0.0, -0.4) * r, INK, 2.4, 0.2, seed_value + 2)
			DoodleDraw.line(ci, center, center + Vector2(0.3, 0.1) * r, INK, 2.4, 0.2, seed_value + 3)
		&"star":
			var star: PackedVector2Array = PackedVector2Array()
			for i: int in STAR_POINTS * 2:
				var a: float = -PI * 0.5 + PI * float(i) / float(STAR_POINTS)
				var rad: float = 0.7 if i % 2 == 0 else 0.3
				star.append(center + Vector2(cos(a), sin(a)) * rad * r)
			DoodleDraw.shape(ci, star, Color(1.0, 0.9, 0.2), INK, 2.0, 0.3, seed_value + 1)
		&"double_jump":
			DoodleDraw.stroke(ci, PackedVector2Array([center + Vector2(-0.4, 0.05) * r, center + Vector2(0.0, -0.35) * r, center + Vector2(0.4, 0.05) * r]), INK, 3.0, false, 0.3, seed_value + 1)
			DoodleDraw.stroke(ci, PackedVector2Array([center + Vector2(-0.4, 0.5) * r, center + Vector2(0.0, 0.1) * r, center + Vector2(0.4, 0.5) * r]), INK, 3.0, false, 0.3, seed_value + 2)
		_:
			pass
