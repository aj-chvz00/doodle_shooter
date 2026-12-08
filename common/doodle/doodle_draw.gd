class_name DoodleDraw
extends RefCounted
## Utilidades de dibujo "a mano": trazos con jitter determinista (misma semilla =
## mismo garabato, sin parpadeo), doble trazo tipo lápiz, relleno desfasado tipo
## marcador, rayado de sombreado y material "boil" (shader de temblor).
## Todas las funciones dibujan sobre un CanvasItem y deben llamarse desde su _draw().

const OUTLINE_COLOR: Color = Color(0.1, 0.1, 0.15)
const DEFAULT_WIDTH: float = 2.5
const DEFAULT_JITTER: float = 1.0
const SECOND_STROKE_SEED_OFFSET: int = 7919
const FILL_SEED_OFFSET: int = 31
const SECOND_STROKE_ALPHA: float = 0.55
const SECOND_STROKE_WIDTH_FACTOR: float = 0.5
const ELLIPSE_SEGMENTS: int = 20
const BOIL_SHADER_PATH: String = "res://common/doodle/boil.gdshader"
const DEFAULT_BOIL_AMPLITUDE: float = 1.1
const DEFAULT_BOIL_FPS: float = 8.0

static var _boil_shader: Shader
static var _shared_boil: ShaderMaterial


## Un único material compartido (proyectiles, efectos) para no crear uno por nodo.
static func shared_boil_material() -> ShaderMaterial:
	if _shared_boil == null:
		_shared_boil = make_boil_material()
	return _shared_boil


## Material de temblor a mano. Asignar al nodo raíz del dibujo; los hijos usan
## use_parent_material = true.
static func make_boil_material(amplitude: float = DEFAULT_BOIL_AMPLITUDE, fps: float = DEFAULT_BOIL_FPS) -> ShaderMaterial:
	if _boil_shader == null:
		_boil_shader = load(BOIL_SHADER_PATH) as Shader
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = _boil_shader
	material.set_shader_parameter("amplitude", amplitude)
	material.set_shader_parameter("fps", fps)
	return material


## Desplaza cada punto de forma pseudoaleatoria pero determinista.
static func wobble(points: PackedVector2Array, amount: float, seed_value: int) -> PackedVector2Array:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var result: PackedVector2Array = PackedVector2Array()
	result.resize(points.size())
	for i: int in points.size():
		result[i] = points[i] + Vector2(rng.randf_range(-amount, amount), rng.randf_range(-amount, amount))
	return result


static func rect_points(rect: Rect2) -> PackedVector2Array:
	return PackedVector2Array([
		rect.position,
		Vector2(rect.end.x, rect.position.y),
		rect.end,
		Vector2(rect.position.x, rect.end.y),
	])


static func ellipse_points(center: Vector2, radii: Vector2, segments: int = ELLIPSE_SEGMENTS) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in segments:
		var angle: float = TAU * float(i) / float(segments)
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	return points


## Trazo de lápiz: línea principal + segundo trazo fino y desfasado.
static func stroke(ci: CanvasItem, points: PackedVector2Array, color: Color = OUTLINE_COLOR,
		width: float = DEFAULT_WIDTH, closed: bool = false, jitter: float = DEFAULT_JITTER,
		seed_value: int = 0) -> void:
	if points.size() < 2:
		return
	var main_line: PackedVector2Array = wobble(points, jitter, seed_value)
	var second_line: PackedVector2Array = wobble(points, jitter, seed_value + SECOND_STROKE_SEED_OFFSET)
	if closed:
		main_line.append(main_line[0])
		second_line.append(second_line[0])
	ci.draw_polyline(main_line, color, width, true)
	var faded: Color = Color(color.r, color.g, color.b, color.a * SECOND_STROKE_ALPHA)
	ci.draw_polyline(second_line, faded, width * SECOND_STROKE_WIDTH_FACTOR, true)


## Relleno plano (marcador) con el contorno encima.
static func shape(ci: CanvasItem, points: PackedVector2Array, fill: Color, outline: Color = OUTLINE_COLOR,
		width: float = DEFAULT_WIDTH, jitter: float = DEFAULT_JITTER, seed_value: int = 0) -> void:
	if fill.a > 0.0 and points.size() >= 3:
		ci.draw_colored_polygon(wobble(points, jitter, seed_value + FILL_SEED_OFFSET), fill)
	stroke(ci, points, outline, width, true, jitter, seed_value)


static func ellipse(ci: CanvasItem, center: Vector2, radii: Vector2, fill: Color, outline: Color = OUTLINE_COLOR,
		width: float = DEFAULT_WIDTH, jitter: float = DEFAULT_JITTER, seed_value: int = 0) -> void:
	shape(ci, ellipse_points(center, radii), fill, outline, width, jitter, seed_value)


static func line(ci: CanvasItem, from: Vector2, to: Vector2, color: Color = OUTLINE_COLOR,
		width: float = DEFAULT_WIDTH, jitter: float = DEFAULT_JITTER, seed_value: int = 0) -> void:
	stroke(ci, PackedVector2Array([from, from.lerp(to, 0.5), to]), color, width, false, jitter, seed_value)


## Rayado diagonal (sombreado de lápiz) dentro de un rectángulo.
static func hatch_rect(ci: CanvasItem, rect: Rect2, color: Color, spacing: float = 7.0,
		width: float = 1.2, jitter: float = 0.6, seed_value: int = 0) -> void:
	if rect.size.x <= 0.0 or rect.size.y <= 0.0 or spacing <= 0.5:
		return
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var w: float = rect.size.x
	var h: float = rect.size.y
	var k: float = 0.0
	while k < w + h:
		var t0: float = maxf(0.0, k - w)
		var t1: float = minf(h, k)
		if t0 < t1:
			var a: Vector2 = rect.position + Vector2(k - t0, t0)
			var b: Vector2 = rect.position + Vector2(k - t1, t1)
			var j: Vector2 = Vector2(rng.randf_range(-jitter, jitter), rng.randf_range(-jitter, jitter))
			ci.draw_line(a + j, b + j, color, width, true)
		k += spacing
