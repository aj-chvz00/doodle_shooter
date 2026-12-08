class_name AntonChigurr
extends BaseBoss
## Jefe final del Cap. 1: "Anton Chigurr" (parodia satírica de un asesino de cine,
## con nombre y personaje alterados). Pistola neumática de ganado y una MONEDA que
## decide el ataque: CARA = patrón A, CRUZ = patrón B. La moneda se lanza (1 s) y
## se ve el resultado; después se muestra un aviso del patrón (0,5-0,7 s) y se
## fija el objetivo, así hay tiempo para esquivar. 3 fases (66 % y 33 % de vida).

const HEADS: StringName = &"heads"
const TAILS: StringName = &"tails"
const COIN_TIME: float = 1.0
const PREVIEW_TIMES: PackedFloat32Array = [0.7, 0.6, 0.5]
const COOLDOWNS: PackedFloat32Array = [2.2, 1.8, 1.4]
const MOVE_SPEEDS: PackedFloat32Array = [90.0, 110.0, 130.0]
const KEEP_DISTANCE_MIN: float = 380.0
const KEEP_DISTANCE_MAX: float = 620.0
const RECOVER_PADDING: float = 0.5
const MUZZLE_FORWARD: float = 46.0
const MUZZLE_UP: float = -40.0
const COIN_PEAK: float = 130.0
const COIN_RADIUS: float = 14.0
const COIN_SPINS: float = 3.0
const CONE_LENGTH: float = 320.0
const RAIN_MARK_HEIGHT: float = 520.0
const RING_PREVIEW_BASE: float = 50.0
const RING_PREVIEW_GROWTH: float = 40.0
const MAX_SEED: int = 2000000000
const SUIT_COLOR: Color = Color(0.16, 0.16, 0.19)
const SHIRT_COLOR: Color = Color(0.95, 0.95, 0.95)
const HAIR_COLOR: Color = Color(0.35, 0.25, 0.15)
const GUN_COLOR: Color = Color(0.55, 0.58, 0.62)
const TANK_COLOR: Color = Color(0.35, 0.65, 0.65)
const GOLD: Color = Color(1.0, 0.82, 0.2)
const OUTLINE: Color = Color(0.08, 0.08, 0.12)

var _patterns: Dictionary = {}
var _steps: Array[Dictionary] = []
var _locked: bool = false
var _attack_origin: Vector2 = Vector2.ZERO
var _attack_target: Vector2 = Vector2.ZERO
var _recover: float = 1.0
var _rain_xs: PackedFloat32Array = PackedFloat32Array()
var _last_results: Array[StringName] = []


func _build_extra() -> void:
	_patterns[&"fan7"] = _make_pattern({"kind": BulletPattern.Kind.FAN, "bullet_count": 7, "spread_degrees": 60.0,
			"bullet_speed": 300.0, "bullet_lifetime": 3.0})
	_patterns[&"fan9"] = _make_pattern({"kind": BulletPattern.Kind.FAN, "bullet_count": 9, "spread_degrees": 70.0,
			"bullet_speed": 310.0, "bullet_lifetime": 3.0})
	_patterns[&"rain16"] = _make_pattern({"kind": BulletPattern.Kind.RAIN, "bullet_count": 16, "rain_width": 760.0,
			"rain_height": 480.0, "duration": 1.4, "bullet_speed": 280.0, "bullet_lifetime": 3.5})
	_patterns[&"rain22"] = _make_pattern({"kind": BulletPattern.Kind.RAIN, "bullet_count": 22, "rain_width": 860.0,
			"rain_height": 480.0, "duration": 1.6, "bullet_speed": 300.0, "bullet_lifetime": 3.5})
	_patterns[&"ring14"] = _make_pattern({"kind": BulletPattern.Kind.RING, "bullet_count": 14, "bullet_speed": 230.0,
			"bullet_lifetime": 4.0})
	_patterns[&"ring16"] = _make_pattern({"kind": BulletPattern.Kind.RING, "bullet_count": 16, "rings": 2,
			"burst_interval": 0.4, "bullet_speed": 240.0, "bullet_lifetime": 4.0})
	_patterns[&"burst5"] = _make_pattern({"kind": BulletPattern.Kind.AIMED_BURST, "bullet_count": 5, "burst_interval": 0.1,
			"spread_degrees": 4.0, "bullet_speed": 360.0, "bullet_lifetime": 3.0})
	_patterns[&"spiral28"] = _make_pattern({"kind": BulletPattern.Kind.SPIRAL, "bullet_count": 28, "duration": 1.8,
			"arms": 2, "rotation_step_degrees": 20.0, "bullet_speed": 220.0, "bullet_lifetime": 4.0})
	_patterns[&"wave8"] = _make_pattern({"kind": BulletPattern.Kind.WAVE, "bullet_count": 8, "burst_interval": 0.12,
			"wave_amplitude": 40.0, "wave_frequency": 6.0, "bullet_speed": 280.0, "bullet_lifetime": 4.0})


func _make_pattern(props: Dictionary) -> BulletPattern:
	var pattern: BulletPattern = BulletPattern.new()
	for key: Variant in props:
		pattern.set(String(key), props[key])
	return pattern


# ------------------------------------------------------------ Diálogos
func boss_name() -> String:
	return "Anton Chigurr"


func intro_lines() -> PackedStringArray:
	return PackedStringArray([
		"ANTON CHIGURR: Buenas tardes. ¿Sabes qué hay dentro del maletín?",
		"ANTON CHIGURR: Yo tampoco. Por eso lo decidirá una moneda.",
		"ANTON CHIGURR: Llama. (A la moneda, no a mí. Es la costumbre.)",
	])


func phase_lines(new_phase: int) -> PackedStringArray:
	if new_phase == 2:
		return PackedStringArray(["ANTON CHIGURR: Interesante. La moneda dice que sigas vivo. Qué descuido."])
	return PackedStringArray(["ANTON CHIGURR: Esto empieza a ser personal. La moneda también está enfadada."])


func defeat_lines() -> PackedStringArray:
	return PackedStringArray([
		"ANTON CHIGURR: La moneda... siempre tuvo razón...",
		"ANTON CHIGURR: ¿Era cara o cruz? Ya no importa.",
	])


# ------------------------------------------------------------ Ataques
func telegraph_time_for(_id: StringName) -> float:
	return COIN_TIME + PREVIEW_TIMES[clampi(phase - 1, 0, 2)]


func recover_time_for(_id: StringName) -> float:
	return _recover


func cooldown_for(current_phase: int) -> float:
	return COOLDOWNS[clampi(current_phase - 1, 0, 2)]


## La moneda decide: cara o cruz (nunca tres veces seguidas lo mismo).
func pick_attack() -> StringName:
	var heads: bool = randf() < 0.5
	if _last_results.size() >= 2 and _last_results[-1] == _last_results[-2]:
		heads = _last_results[-1] == TAILS
	var result: StringName = HEADS if heads else TAILS
	_last_results.append(result)
	if _last_results.size() > 2:
		_last_results.pop_front()
	return result


func on_attack_start(_id: StringName) -> void:
	_locked = false
	_steps.clear()
	_rain_xs.clear()
	AudioManager.play_sfx(&"throw", -4.0, 1.4)


func on_telegraph_tick(id: StringName, ratio: float) -> void:
	var coin_fraction: float = COIN_TIME / telegraph_time_for(id)
	if not _locked and ratio >= coin_fraction:
		_lock_attack(id)
		AudioManager.play_sfx(&"laser_warn", -6.0)


func on_attack_end() -> void:
	super()
	_locked = false


## Fija origen y objetivo y calcula el aviso del patrón (los disparos usan la misma semilla).
func _lock_attack(id: StringName) -> void:
	_locked = true
	aim_locked = true
	_attack_origin = muzzle_position()
	_attack_target = target_chest()
	_steps = _steps_for(id)
	_rain_xs.clear()
	var longest: float = 0.0
	for step: Dictionary in _steps:
		var pattern: BulletPattern = step["pattern"] as BulletPattern
		pattern.random_seed = randi_range(1, MAX_SEED)
		longest = maxf(longest, _step_duration(step))
		if pattern.kind == BulletPattern.Kind.RAIN:
			for shot: Dictionary in pattern.compute_shots(_attack_origin, _attack_target):
				_rain_xs.append((shot["position"] as Vector2).x)
	_recover = longest + RECOVER_PADDING


func perform_attack(id: StringName) -> void:
	if not _locked:
		_lock_attack(id)
	for step: Dictionary in _steps:
		runner.fire(step["pattern"] as BulletPattern, _attack_origin, _attack_target, null, float(step["delay"]))
	AudioManager.play_sfx(&"shoot_heavy", -2.0, 0.8)
	Events.camera_shake_requested.emit(5.0, 0.15)


func _steps_for(id: StringName) -> Array[Dictionary]:
	var heads: bool = id == HEADS
	var steps: Array[Dictionary] = []
	match phase:
		1:
			if heads:
				steps = [_step(&"fan7", 0.0), _step(&"fan7", 0.5), _step(&"fan7", 1.0)]
			else:
				steps = [_step(&"rain16", 0.0)]
		2:
			if heads:
				steps = [_step(&"ring14", 0.0), _step(&"burst5", 0.9)]
			else:
				steps = [_step(&"spiral28", 0.0)]
		_:
			if heads:
				steps = [_step(&"fan9", 0.0), _step(&"ring16", 0.8), _step(&"fan9", 1.6)]
			else:
				steps = [_step(&"rain22", 0.0), _step(&"wave8", 0.8)]
	return steps


func _step(pattern_name: StringName, delay: float) -> Dictionary:
	return {"pattern": _patterns[pattern_name], "delay": delay}


func _step_duration(step: Dictionary) -> float:
	var pattern: BulletPattern = step["pattern"] as BulletPattern
	var total: float = float(step["delay"])
	match pattern.kind:
		BulletPattern.Kind.SPIRAL, BulletPattern.Kind.RAIN:
			total += pattern.duration
		BulletPattern.Kind.AIMED_BURST, BulletPattern.Kind.WAVE:
			total += float(pattern.bullet_count) * pattern.burst_interval
		BulletPattern.Kind.RING:
			total += float(maxi(pattern.rings - 1, 0)) * pattern.burst_interval
	return total


# ------------------------------------------------------------ Movimiento
func muzzle_position() -> Vector2:
	return global_position + Vector2(float(facing) * MUZZLE_FORWARD, MUZZLE_UP) * data.body_scale


func fight_move(delta: float) -> void:
	var target: Player = get_target()
	if target == null:
		stop(delta)
		return
	var distance: float = absf(target.global_position.x - global_position.x)
	var toward: float = float(facing)
	var speed: float = MOVE_SPEEDS[clampi(phase - 1, 0, 2)]
	if distance > KEEP_DISTANCE_MAX and not is_on_wall():
		walk(toward, speed, delta)
	elif distance < KEEP_DISTANCE_MIN and not is_on_wall():
		walk(-toward, speed, delta)
	else:
		stop(delta)


# ------------------------------------------------------------ Dibujo
func _draw_boss_body() -> void:
	var s: float = data.body_scale
	var head_y: float = -44.0 * s
	var hip_y: float = -17.0 * s
	var neck_y: float = head_y + 10.0 * s
	var w: float = 9.0 * s
	var moving: bool = absf(velocity.x) > 12.0 and is_on_floor()
	var frame: int = (floori(_anim_time * 8.0) % 4) if moving else 0
	# Tanque de aire a la espalda
	DoodleDraw.ellipse(self, Vector2(-13.0, (neck_y + hip_y) * 0.5 / s) * s, Vector2(6.0, 13.0) * s, TANK_COLOR, OUTLINE, 2.4, 0.5, 801)
	# Piernas (pantalón del traje)
	var hip: Vector2 = Vector2(0.0, hip_y)
	for i: int in 2:
		var foot: Vector2 = Vector2(-6.0 + 12.0 * float(i), 0.0) * s
		if moving:
			var phase_angle: float = float(frame) * TAU / 4.0 + PI * float(i)
			foot = Vector2(sin(phase_angle) * 12.0, -maxf(0.0, cos(phase_angle)) * 6.0) * s
		DoodleDraw.stroke(self, PackedVector2Array([hip, hip.lerp(foot, 0.5) + Vector2(3.0 * s, 0.0), foot, foot + Vector2(6.0 * s, 0.0)]),
				SUIT_COLOR, 5.0 * s, false, 0.8, 810 + i)
	# Torso: traje oscuro, camisa blanca en V, corbata negra
	var torso: PackedVector2Array = PackedVector2Array([
		Vector2(-w, neck_y), Vector2(w, neck_y), Vector2(w - 1.0, hip_y), Vector2(-(w - 1.0), hip_y)])
	DoodleDraw.shape(self, torso, SUIT_COLOR, OUTLINE, 2.6, 1.0, 820)
	var shirt: PackedVector2Array = PackedVector2Array([
		Vector2(-4.0 * s, neck_y), Vector2(4.0 * s, neck_y), Vector2(0.0, neck_y + 16.0 * s)])
	DoodleDraw.shape(self, shirt, SHIRT_COLOR, OUTLINE, 1.6, 0.3, 821)
	DoodleDraw.line(self, Vector2(0.0, neck_y + 2.0 * s), Vector2(0.0, neck_y + 14.0 * s), OUTLINE, 3.0, 0.2, 822)
	# Cabeza con corte de pelo "de cuenco"
	var head: Vector2 = Vector2(0.0, head_y)
	DoodleDraw.ellipse(self, head, Vector2(11.0, 11.0) * s, Color(0.96, 0.88, 0.76), OUTLINE, 2.6, 0.9, 830)
	var hair: PackedVector2Array = PackedVector2Array()
	for i: int in 11:
		var a: float = PI + PI * float(i) / 10.0
		hair.append(head + Vector2(cos(a), sin(a)) * 13.5 * s)
	hair.append(head + Vector2(12.5, -3.0) * s)
	hair.append(head + Vector2(-12.5, -3.0) * s)
	DoodleDraw.shape(self, hair, HAIR_COLOR, OUTLINE, 2.4, 0.5, 831)
	# Mirada fría: dos rayas y boca recta
	DoodleDraw.line(self, head + Vector2(2.0, -0.5) * s, head + Vector2(5.5, -0.5) * s, OUTLINE, 2.2, 0.1, 832)
	DoodleDraw.line(self, head + Vector2(7.0, -0.5) * s, head + Vector2(10.0, -0.5) * s, OUTLINE, 2.2, 0.1, 833)
	DoodleDraw.line(self, head + Vector2(4.0, 5.5) * s, head + Vector2(9.0, 5.5) * s, OUTLINE, 2.0, 0.1, 834)


func _draw_boss_front() -> void:
	_draw_cattle_gun()
	if is_telegraphing:
		_draw_coin()
		_draw_preview()


## Pistola neumática de ganado con manguera al tanque.
func _draw_cattle_gun() -> void:
	var s: float = data.body_scale
	var shoulder: Vector2 = Vector2(float(facing) * SHOULDER_OFFSET.x, SHOULDER_OFFSET.y) * s
	var hand: Vector2 = shoulder + aim_direction * 16.0 * s
	var angle: float = aim_direction.angle()
	DoodleDraw.line(self, shoulder, hand, OUTLINE, 8.0 * s, 0.4, 840)
	DoodleDraw.line(self, shoulder, hand, SUIT_COLOR, 5.0 * s, 0.3, 841)
	draw_set_transform(hand, angle, Vector2(1.0, -1.0 if cos(angle) < 0.0 else 1.0) * s)
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(0.0, -8.0, 26.0, 14.0)), GUN_COLOR, OUTLINE, 2.2, 0.4, 842)
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(26.0, -5.0, 16.0, 8.0)), Color(0.3, 0.3, 0.34), OUTLINE, 2.0, 0.3, 843)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(2, 6), Vector2(12, 6), Vector2(8, 18), Vector2(0, 18)]), Color(0.25, 0.22, 0.2), OUTLINE, 2.0, 0.3, 844)
	DoodleDraw.stroke(self, PackedVector2Array([Vector2(4.0, -6.0), Vector2(-10.0, -14.0), Vector2(-24.0, -6.0)]), TANK_COLOR, 3.0, false, 0.3, 845)
	draw_set_transform(shake_offset, 0.0, Vector2.ONE)


func _draw_coin() -> void:
	var total: float = telegraph_time_for(attack_id)
	var coin_fraction: float = COIN_TIME / total
	var t: float = clampf(telegraph_ratio / coin_fraction, 0.0, 1.0)
	var s: float = data.body_scale
	var base: Vector2 = Vector2(0.0, -(44.0 + 12.0) * s - 24.0)
	var pos: Vector2 = base + Vector2(0.0, -sin(t * PI) * COIN_PEAK)
	var spin: float = absf(cos(t * TAU * COIN_SPINS)) if t < 1.0 else 1.0
	var width: float = maxf(2.0, COIN_RADIUS * spin)
	DoodleDraw.ellipse(self, pos, Vector2(width, COIN_RADIUS), GOLD, Color(0.45, 0.3, 0.05), 2.4, 0.4, 850)
	if t >= 1.0:
		var text: String = "CARA" if attack_id == HEADS else "CRUZ"
		var label_pos: Vector2 = pos + Vector2(-60.0, -26.0)
		draw_string_outline(ThemeDB.fallback_font, label_pos, text, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 30, 8, Color(0.1, 0.1, 0.15))
		draw_string(ThemeDB.fallback_font, label_pos, text, HORIZONTAL_ALIGNMENT_CENTER, 120.0, 30, GOLD)


## Aviso del patrón elegido (ya con el objetivo fijado).
func _draw_preview() -> void:
	if not _locked:
		return
	var total: float = telegraph_time_for(attack_id)
	var coin_fraction: float = COIN_TIME / total
	var progress: float = clampf((telegraph_ratio - coin_fraction) / maxf(1.0 - coin_fraction, 0.01), 0.0, 1.0)
	var alpha: float = 0.25 + 0.5 * progress
	var color: Color = Color(WARNING_COLOR, alpha)
	var origin: Vector2 = to_local(_attack_origin)
	var aim: float = (_attack_target - _attack_origin).angle()
	for step: Dictionary in _steps:
		var pattern: BulletPattern = step["pattern"] as BulletPattern
		match pattern.kind:
			BulletPattern.Kind.FAN:
				var half: float = deg_to_rad(pattern.spread_degrees) * 0.5
				draw_line(origin, origin + Vector2.from_angle(aim - half) * CONE_LENGTH, color, 2.0, true)
				draw_line(origin, origin + Vector2.from_angle(aim + half) * CONE_LENGTH, color, 2.0, true)
			BulletPattern.Kind.AIMED_BURST, BulletPattern.Kind.WAVE:
				draw_line(origin, origin + Vector2.from_angle(aim) * CONE_LENGTH, color, 2.0, true)
			BulletPattern.Kind.RING, BulletPattern.Kind.SPIRAL:
				draw_arc(origin, RING_PREVIEW_BASE + RING_PREVIEW_GROWTH * progress, 0.0, TAU, 32, color, 3.0, true)
	for x: float in _rain_xs:
		var local_x: float = to_local(Vector2(x, global_position.y)).x
		draw_line(Vector2(local_x, -RAIN_MARK_HEIGHT), Vector2(local_x, 0.0), Color(WARNING_COLOR, alpha * 0.5), 2.0, true)
		draw_colored_polygon(PackedVector2Array([Vector2(local_x - 8.0, 0.0), Vector2(local_x + 8.0, 0.0), Vector2(local_x, -14.0)]), color)


const WARNING_COLOR: Color = Color(1.0, 0.15, 0.1)
