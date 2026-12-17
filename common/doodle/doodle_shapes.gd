class_name DoodleShapes
extends RefCounted
## Reusable drawings made with DoodleDraw: heart, skin hats, flames
## and the 13 weapons. Weapons are drawn with the origin at the HAND pointing along +X.
## Each weapon is defined at its "natural" size (NATURAL_WIDTH) and scaled with size.x.

const HEART_POINTS: int = 24
const DEFAULT_NATURAL_WIDTH: float = 36.0
const WEAPON_OUTLINE_WIDTH: float = 2.2
const WEAPON_JITTER: float = 0.4
const METAL_COLOR: Color = Color(0.62, 0.65, 0.70)
const DARK_COLOR: Color = Color(0.30, 0.32, 0.36)
const GRIP_COLOR: Color = Color(0.28, 0.24, 0.22)
const WOOD_COLOR: Color = Color(0.62, 0.42, 0.25)
const OLIVE_COLOR: Color = Color(0.45, 0.52, 0.36)
const TAN_COLOR: Color = Color(0.76, 0.66, 0.48)
const ORANGE_COLOR: Color = Color(0.92, 0.52, 0.20)
const YELLOW_COLOR: Color = Color(1.0, 0.88, 0.30)
const RED_COLOR: Color = Color(0.82, 0.30, 0.26)
const FLAME_OUTLINE: Color = Color(0.5, 0.15, 0.05)
const SKIN_PAPER_COLOR: Color = Color(1.0, 0.93, 0.80)

## Natural width (in px) of each weapon drawing.
const NATURAL_WIDTH: Dictionary = {
	&"beretta": 36.0, &"uzi": 38.0, &"mp5": 48.0, &"ar15": 56.0, &"ak47": 58.0,
	&"fal": 60.0, &"scar_l": 56.0, &"m249": 72.0, &"minigun": 64.0,
	&"rocket_launcher": 88.0, &"flamethrower": 62.0, &"grenade": 16.0, &"molotov": 26.0,
	&"shotgun": 72.0,
}


static func natural_width(kind: StringName) -> float:
	return float(NATURAL_WIDTH.get(kind, DEFAULT_NATURAL_WIDTH))


static func draw_heart(ci: CanvasItem, center: Vector2, size: float, fill: Color, outline: Color, seed_value: int = 1) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in HEART_POINTS:
		var t: float = TAU * float(i) / float(HEART_POINTS)
		var x: float = 16.0 * pow(sin(t), 3.0)
		var y: float = -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		points.append(center + Vector2(x, y) * (size / 16.0))
	DoodleDraw.shape(ci, points, fill, outline, 1.8, 0.3, seed_value)


## Hand-drawn lightning bolt (energy symbol), centered on `center`.
static func draw_bolt(ci: CanvasItem, center: Vector2, size: float, fill: Color, outline: Color, seed_value: int = 1) -> void:
	var unit: float = size / 16.0
	var points: PackedVector2Array = PackedVector2Array([
		Vector2(3.0, -16.0), Vector2(-9.0, 2.0), Vector2(-1.0, 2.0),
		Vector2(-4.0, 16.0), Vector2(9.0, -4.0), Vector2(1.0, -4.0)])
	for i: int in points.size():
		points[i] = center + points[i] * unit
	DoodleDraw.shape(ci, points, fill, outline, 1.8, 0.3, seed_value)


## Hand-drawn flame: base at `base`, tip pointing up.
static func draw_flame(ci: CanvasItem, base: Vector2, height: float, width: float, seed_value: int,
		outer: Color = ORANGE_COLOR, inner: Color = YELLOW_COLOR) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var tip_x: float = rng.randf_range(-width * 0.3, width * 0.3)
	var outer_points: PackedVector2Array = PackedVector2Array([
		base + Vector2(-width * 0.5, 0.0), base + Vector2(-width * 0.55, -height * 0.4),
		base + Vector2(tip_x, -height), base + Vector2(width * 0.5, -height * 0.45),
		base + Vector2(width * 0.5, 0.0)])
	DoodleDraw.shape(ci, outer_points, outer, FLAME_OUTLINE, 1.6, 0.4, seed_value)
	var inner_points: PackedVector2Array = PackedVector2Array([
		base + Vector2(-width * 0.25, 0.0), base + Vector2(-width * 0.28, -height * 0.25),
		base + Vector2(tip_x * 0.5, -height * 0.58), base + Vector2(width * 0.28, -height * 0.25),
		base + Vector2(width * 0.25, 0.0)])
	DoodleDraw.shape(ci, inner_points, inner, Color(inner, 0.0), 1.0, 0.3, seed_value + 1)


## Head accessory according to SkinData.hat_kind (helmet, hat_tie, cowboy_hat, ninja_band).
static func draw_hat(ci: CanvasItem, kind: StringName, head: Vector2, r: float, skin: SkinData) -> void:
	var outline: Color = skin.outline_color
	match kind:
		&"helmet":
			var dome: PackedVector2Array = PackedVector2Array()
			for i: int in 11:
				var a: float = PI + PI * float(i) / 10.0
				dome.append(head + Vector2(cos(a), sin(a)) * (r + 3.0))
			DoodleDraw.shape(ci, dome, skin.accent_color, outline, 2.4, 0.6, 11)
			DoodleDraw.line(ci, head + Vector2(-r - 3.0, 0.0), head + Vector2(r + 3.0, 0.0), outline, 2.4, 0.5, 12)
		&"hat_tie":
			var brim: PackedVector2Array = DoodleDraw.ellipse_points(head + Vector2(0.0, -r * 0.55), Vector2(r * 1.7, r * 0.35), 14)
			DoodleDraw.shape(ci, brim, skin.outline_color.lightened(0.15), outline, 2.2, 0.5, 13)
			var crown: PackedVector2Array = PackedVector2Array([
				head + Vector2(-r * 0.85, -r * 0.55), head + Vector2(-r * 0.7, -r * 1.5),
				head + Vector2(r * 0.7, -r * 1.5), head + Vector2(r * 0.85, -r * 0.55)])
			DoodleDraw.shape(ci, crown, skin.outline_color.lightened(0.15), outline, 2.2, 0.5, 14)
			DoodleDraw.line(ci, head + Vector2(-r * 0.82, -r * 0.8), head + Vector2(r * 0.82, -r * 0.8), skin.accent_color, 3.0, 0.3, 15)
		&"cowboy_hat":
			var brim_cb: PackedVector2Array = PackedVector2Array([
				head + Vector2(-r * 2.1, -r * 0.75), head + Vector2(-r, -r * 0.3),
				head + Vector2(r, -r * 0.3), head + Vector2(r * 2.1, -r * 0.75),
				head + Vector2(r, -r * 0.6), head + Vector2(-r, -r * 0.6)])
			DoodleDraw.shape(ci, brim_cb, skin.accent_color, outline, 2.2, 0.5, 16)
			var crown_cb: PackedVector2Array = PackedVector2Array([
				head + Vector2(-r * 0.9, -r * 0.55), head + Vector2(-r * 0.8, -r * 1.5),
				head + Vector2(0.0, -r * 1.25), head + Vector2(r * 0.8, -r * 1.5),
				head + Vector2(r * 0.9, -r * 0.55)])
			DoodleDraw.shape(ci, crown_cb, skin.accent_color, outline, 2.2, 0.5, 17)
		&"ninja_band":
			var left: Vector2 = head + Vector2(-r, -r * 0.35)
			var right: Vector2 = head + Vector2(r, -r * 0.35)
			DoodleDraw.line(ci, left, right, skin.accent_color, 5.0, 0.3, 18)
			DoodleDraw.stroke(ci, PackedVector2Array([left, left + Vector2(-9.0, 3.0), left + Vector2(-17.0, 1.0)]), skin.accent_color, 3.5, false, 0.4, 19)
			DoodleDraw.stroke(ci, PackedVector2Array([left, left + Vector2(-8.0, 8.0), left + Vector2(-15.0, 9.0)]), skin.accent_color, 3.5, false, 0.4, 20)
		_:
			pass


# --------------------------------------------------------------- Weapons
## Draws a weapon with the origin at the hand. size.x scales the natural drawing.
## `angle` rotates the weapon (enemies); `mirror` flips it on Y so it is not upside down.
static func draw_weapon(ci: CanvasItem, kind: StringName, size: Vector2, origin: Vector2 = Vector2.ZERO,
		seed_value: int = 7, angle: float = 0.0, mirror: bool = false) -> void:
	var k: float = size.x / natural_width(kind)
	ci.draw_set_transform(origin, angle, Vector2(k, -k if mirror else k))
	match kind:
		&"beretta": _beretta(ci, seed_value)
		&"uzi": _uzi(ci, seed_value)
		&"mp5": _mp5(ci, seed_value)
		&"ar15": _ar15(ci, seed_value)
		&"ak47": _ak47(ci, seed_value)
		&"fal": _fal(ci, seed_value)
		&"scar_l": _scar_l(ci, seed_value)
		&"m249": _m249(ci, seed_value)
		&"minigun": _minigun(ci, seed_value)
		&"rocket_launcher": _rocket_launcher(ci, seed_value)
		&"flamethrower": _flamethrower(ci, seed_value)
		&"grenade": _grenade(ci, seed_value)
		&"molotov": _molotov(ci, seed_value)
		&"shotgun": _shotgun(ci, seed_value)
		_: _generic_gun(ci, seed_value)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


static func _poly(ci: CanvasItem, points: PackedVector2Array, fill: Color, seed_value: int) -> void:
	DoodleDraw.shape(ci, points, fill, DoodleDraw.OUTLINE_COLOR, WEAPON_OUTLINE_WIDTH, WEAPON_JITTER, seed_value)


static func _box(ci: CanvasItem, x: float, y: float, w: float, h: float, fill: Color, seed_value: int) -> void:
	_poly(ci, DoodleDraw.rect_points(Rect2(x, y, w, h)), fill, seed_value)


static func _grip(ci: CanvasItem, fill: Color, seed_value: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(-2, 0), Vector2(6, 0), Vector2(4, 12), Vector2(-4, 12)]), fill, seed_value)


static func _line(ci: CanvasItem, points: PackedVector2Array, seed_value: int, width: float = 2.0) -> void:
	DoodleDraw.stroke(ci, points, DoodleDraw.OUTLINE_COLOR, width, false, 0.3, seed_value)


static func _beretta(ci: CanvasItem, s: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(0, -1), Vector2(9, -1), Vector2(6, 12), Vector2(-3, 12)]), GRIP_COLOR, s)
	_box(ci, 2, -1, 24, 4, METAL_COLOR, s + 1)
	_poly(ci, PackedVector2Array([Vector2(0, -8), Vector2(34, -8), Vector2(36, -5), Vector2(34, -1), Vector2(0, -1)]), METAL_COLOR.lightened(0.1), s + 2)
	_line(ci, PackedVector2Array([Vector2(12, 3), Vector2(14, 7), Vector2(20, 7), Vector2(20, 3)]), s + 3, 1.8)


static func _generic_gun(ci: CanvasItem, s: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(0, 0), Vector2(8, 0), Vector2(5, 11), Vector2(-3, 11)]), GRIP_COLOR, s)
	_box(ci, 0, -7, 34, 7, METAL_COLOR, s + 1)


static func _uzi(ci: CanvasItem, s: int) -> void:
	_line(ci, PackedVector2Array([Vector2(-6, -6), Vector2(-17, -6), Vector2(-17, 1), Vector2(-6, 1)]), s)
	_grip(ci, GRIP_COLOR, s + 1)
	_box(ci, 8, 0, 7, 16, DARK_COLOR, s + 2)
	_box(ci, -6, -9, 34, 9, METAL_COLOR, s + 3)
	_box(ci, 28, -7, 10, 4, DARK_COLOR, s + 4)
	_box(ci, 2, -11, 6, 2, DARK_COLOR, s + 5)


static func _mp5(ci: CanvasItem, s: int) -> void:
	_line(ci, PackedVector2Array([Vector2(-4, -7), Vector2(-18, -5), Vector2(-20, 2)]), s)
	_poly(ci, PackedVector2Array([Vector2(11, 0), Vector2(18, 0), Vector2(22, 14), Vector2(15, 16)]), DARK_COLOR, s + 1)
	_grip(ci, GRIP_COLOR, s + 2)
	_box(ci, -4, -9, 30, 9, METAL_COLOR, s + 3)
	_box(ci, 26, -8, 14, 7, DARK_COLOR, s + 4)
	_box(ci, 40, -6, 8, 3, METAL_COLOR, s + 5)
	_box(ci, 4, -11, 8, 2, DARK_COLOR, s + 6)


static func _ar15(ci: CanvasItem, s: int) -> void:
	_box(ci, -18, -9, 14, 8, DARK_COLOR, s)
	_box(ci, 8, 0, 7, 13, DARK_COLOR, s + 1)
	_grip(ci, GRIP_COLOR, s + 2)
	_box(ci, -4, -10, 24, 10, METAL_COLOR, s + 3)
	_box(ci, 0, -13, 14, 3, DARK_COLOR, s + 4)
	_box(ci, 20, -9, 22, 7, DARK_COLOR, s + 5)
	_box(ci, 42, -7, 14, 3, METAL_COLOR, s + 6)
	_poly(ci, PackedVector2Array([Vector2(46, -7), Vector2(48, -11), Vector2(50, -7)]), DARK_COLOR, s + 7)


static func _ak47(ci: CanvasItem, s: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(-20, -9), Vector2(-4, -9), Vector2(-4, 1), Vector2(-18, 5)]), WOOD_COLOR, s)
	_poly(ci, PackedVector2Array([Vector2(8, -1), Vector2(16, -1), Vector2(19, 8), Vector2(26, 15), Vector2(18, 17), Vector2(10, 9)]), DARK_COLOR, s + 1)
	_poly(ci, PackedVector2Array([Vector2(-2, -1), Vector2(6, -1), Vector2(4, 11), Vector2(-4, 11)]), WOOD_COLOR, s + 2)
	_box(ci, -4, -9, 22, 8, METAL_COLOR, s + 3)
	_box(ci, 22, -12, 16, 3, DARK_COLOR, s + 4)
	_box(ci, 18, -8, 18, 6, WOOD_COLOR, s + 5)
	_box(ci, 36, -6, 18, 3, METAL_COLOR, s + 6)
	_box(ci, 52, -10, 2, 5, DARK_COLOR, s + 7)


static func _fal(ci: CanvasItem, s: int) -> void:
	_box(ci, -20, -9, 16, 8, WOOD_COLOR, s)
	_box(ci, 10, -1, 7, 12, DARK_COLOR, s + 1)
	_grip(ci, GRIP_COLOR, s + 2)
	_box(ci, -4, -10, 24, 9, METAL_COLOR, s + 3)
	_box(ci, 0, -12, 22, 2, DARK_COLOR, s + 4)
	_box(ci, 20, -9, 18, 7, WOOD_COLOR, s + 5)
	_box(ci, 38, -7, 16, 3, METAL_COLOR, s + 6)
	_box(ci, 54, -8, 6, 5, DARK_COLOR, s + 7)


static func _scar_l(ci: CanvasItem, s: int) -> void:
	_box(ci, -16, -9, 12, 8, TAN_COLOR, s)
	_box(ci, 10, 0, 7, 13, DARK_COLOR, s + 1)
	_grip(ci, DARK_COLOR, s + 2)
	_box(ci, -4, -11, 26, 11, TAN_COLOR, s + 3)
	_box(ci, 2, -14, 28, 2, DARK_COLOR, s + 4)
	_box(ci, 22, -9, 18, 8, TAN_COLOR, s + 5)
	_box(ci, 40, -7, 14, 3, DARK_COLOR, s + 6)


static func _m249(ci: CanvasItem, s: int) -> void:
	_line(ci, PackedVector2Array([Vector2(54, -3), Vector2(48, 10)]), s, 2.6)
	_line(ci, PackedVector2Array([Vector2(54, -3), Vector2(60, 10)]), s + 1, 2.6)
	_box(ci, -22, -10, 16, 9, DARK_COLOR, s + 2)
	_box(ci, 6, 0, 16, 14, OLIVE_COLOR, s + 3)
	_grip(ci, GRIP_COLOR, s + 4)
	_box(ci, -6, -11, 34, 11, DARK_COLOR, s + 5)
	_box(ci, 8, -14, 14, 3, METAL_COLOR, s + 6)
	_box(ci, 30, -11, 20, 8, DARK_COLOR, s + 7)
	_box(ci, 28, -9, 36, 4, METAL_COLOR, s + 8)
	_box(ci, 64, -10, 6, 6, DARK_COLOR, s + 9)


static func _minigun(ci: CanvasItem, s: int) -> void:
	DoodleDraw.ellipse(ci, Vector2(-4, -6), Vector2(8, 8), OLIVE_COLOR, DoodleDraw.OUTLINE_COLOR, WEAPON_OUTLINE_WIDTH, WEAPON_JITTER, s)
	_poly(ci, PackedVector2Array([Vector2(2, 0), Vector2(10, 0), Vector2(8, 11), Vector2(0, 11)]), GRIP_COLOR, s + 1)
	_box(ci, 2, -15, 22, 17, DARK_COLOR, s + 2)
	_box(ci, 24, -13, 36, 3, METAL_COLOR, s + 3)
	_box(ci, 24, -8, 36, 3, METAL_COLOR, s + 4)
	_box(ci, 24, -3, 36, 3, METAL_COLOR, s + 5)
	_box(ci, 34, -14, 4, 14, DARK_COLOR, s + 6)
	_box(ci, 52, -14, 4, 14, DARK_COLOR, s + 7)


static func _rocket_launcher(ci: CanvasItem, s: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(-16, -11), Vector2(-22, -15), Vector2(-22, 4), Vector2(-16, 0)]), DARK_COLOR, s)
	_box(ci, -16, -11, 62, 11, OLIVE_COLOR, s + 1)
	_poly(ci, PackedVector2Array([Vector2(46, -12), Vector2(54, -14), Vector2(54, 3), Vector2(46, 1)]), DARK_COLOR, s + 2)
	_poly(ci, PackedVector2Array([Vector2(54, -9), Vector2(66, -5.5), Vector2(54, -2)]), RED_COLOR, s + 3)
	_box(ci, 8, -16, 10, 5, DARK_COLOR, s + 4)
	_box(ci, 28, 0, 3, 8, DARK_COLOR, s + 5)
	_poly(ci, PackedVector2Array([Vector2(4, 0), Vector2(12, 0), Vector2(10, 11), Vector2(2, 11)]), GRIP_COLOR, s + 6)


static func _flamethrower(ci: CanvasItem, s: int) -> void:
	DoodleDraw.ellipse(ci, Vector2(6, 9), Vector2(15, 8), ORANGE_COLOR, DoodleDraw.OUTLINE_COLOR, WEAPON_OUTLINE_WIDTH, WEAPON_JITTER, s)
	_line(ci, PackedVector2Array([Vector2(0, 6), Vector2(0, 12)]), s + 1, 1.6)
	_line(ci, PackedVector2Array([Vector2(12, 4), Vector2(18, -2), Vector2(22, -5)]), s + 2, 2.6)
	_grip(ci, GRIP_COLOR, s + 3)
	_box(ci, 2, -9, 28, 7, DARK_COLOR, s + 4)
	_box(ci, 30, -8, 22, 3, METAL_COLOR, s + 5)
	_poly(ci, PackedVector2Array([Vector2(52, -8), Vector2(61, -5), Vector2(52, -3)]), ORANGE_COLOR, s + 6)


static func _grenade(ci: CanvasItem, s: int) -> void:
	DoodleDraw.ellipse(ci, Vector2(6, 0), Vector2(7, 8), OLIVE_COLOR, DoodleDraw.OUTLINE_COLOR, WEAPON_OUTLINE_WIDTH, WEAPON_JITTER, s)
	_line(ci, PackedVector2Array([Vector2(1, -2), Vector2(11, -2)]), s + 1, 1.4)
	_line(ci, PackedVector2Array([Vector2(1, 3), Vector2(11, 3)]), s + 2, 1.4)
	_box(ci, 2, -11, 9, 3, METAL_COLOR, s + 3)
	DoodleDraw.ellipse(ci, Vector2(12, -10), Vector2(3, 3), Color(0, 0, 0, 0), DoodleDraw.OUTLINE_COLOR, 1.6, 0.2, s + 4)


static func _shotgun(ci: CanvasItem, s: int) -> void:
	_poly(ci, PackedVector2Array([Vector2(-20, -9), Vector2(-4, -9), Vector2(-4, 1), Vector2(-18, 5)]), WOOD_COLOR, s)
	_grip(ci, WOOD_COLOR, s + 1)
	_box(ci, -4, -8, 16, 7, DARK_COLOR, s + 2)
	_box(ci, 12, -3, 36, 3, METAL_COLOR, s + 3)
	_box(ci, 12, -8, 40, 4, METAL_COLOR, s + 4)
	_box(ci, 24, -5, 14, 6, WOOD_COLOR, s + 5)


static func _molotov(ci: CanvasItem, s: int) -> void:
	var glass: Color = Color(0.50, 0.78, 0.62, 0.85)
	_poly(ci, PackedVector2Array([Vector2(-2, -7), Vector2(10, -7), Vector2(10, 8), Vector2(-2, 8)]), glass, s)
	_poly(ci, PackedVector2Array([Vector2(10, -3), Vector2(18, -3), Vector2(18, 3), Vector2(10, 3)]), glass, s + 1)
	_poly(ci, PackedVector2Array([Vector2(18, -2), Vector2(22, -5), Vector2(25, -1), Vector2(22, 3)]), Color(0.9, 0.85, 0.7), s + 2)
	_line(ci, PackedVector2Array([Vector2(0, 2), Vector2(8, 2)]), s + 3, 1.4)
	draw_flame(ci, Vector2(24, -4), 10.0, 7.0, s + 4)
