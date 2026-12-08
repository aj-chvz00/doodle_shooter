class_name BulletPattern
extends Resource
## Patrón de balas estilo "bullet hell". Es un recurso de datos puro: compute_shots()
## devuelve la lista de disparos (con retraso, posición, dirección...) y el
## PatternRunner los va generando en el tiempo.
## Tipos: ráfaga dirigida, abanico, anillo, espiral, lluvia y ondas.

enum Kind { AIMED_BURST, FAN, RING, SPIRAL, RAIN, WAVE }

@export_group("General")
@export var kind: Kind = Kind.AIMED_BURST
## Balas del patrón (en anillo = por anillo; en espiral = pasos).
@export var bullet_count: int = 1
@export var bullet_speed: float = 320.0
@export var bullet_damage: int = 1
@export var bullet_lifetime: float = 4.0

@export_group("Forma")
## Abanico: ángulo total. Ráfaga: dispersión aleatoria.
@export var spread_degrees: float = 0.0
## Ráfaga/ondas/anillos: segundos entre balas (o entre anillos).
@export var burst_interval: float = 0.1
## Espiral/lluvia: duración total en segundos.
@export var duration: float = 1.5
## Anillo: número de anillos consecutivos.
@export var rings: int = 1
## Espiral: número de brazos.
@export var arms: int = 1
@export var start_angle_degrees: float = 0.0
## Espiral: giro entre una bala y la siguiente.
@export var rotation_step_degrees: float = 15.0

@export_group("Lluvia")
@export var rain_width: float = 600.0
@export var rain_height: float = 400.0

@export_group("Ondas")
@export var wave_amplitude: float = 40.0
@export var wave_frequency: float = 6.0

@export_group("Aleatoriedad")
## 0 = distinta cada vez. Distinto de 0 = patrón reproducible.
@export var random_seed: int = 0


## Calcula todos los disparos. `origin` = boca del arma; `target` = punto apuntado.
func compute_shots(origin: Vector2, target: Vector2) -> Array[Dictionary]:
	var shots: Array[Dictionary] = []
	var aim: float = (target - origin).angle()
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	if random_seed != 0:
		rng.seed = random_seed
	else:
		rng.randomize()
	var count: int = maxi(bullet_count, 1)
	match kind:
		Kind.AIMED_BURST:
			for i: int in count:
				var jitter: float = deg_to_rad(spread_degrees) * rng.randf_range(-0.5, 0.5)
				shots.append(_shot(origin, aim + jitter, float(i) * burst_interval))
		Kind.FAN:
			for i: int in count:
				var t: float = 0.5 if count == 1 else float(i) / float(count - 1)
				shots.append(_shot(origin, aim + deg_to_rad(spread_degrees) * (t - 0.5), 0.0))
		Kind.RING:
			for ring: int in maxi(rings, 1):
				for i: int in count:
					var angle: float = deg_to_rad(start_angle_degrees) + TAU * float(i) / float(count) \
							+ (PI / float(count)) * float(ring % 2)
					shots.append(_shot(origin, angle, float(ring) * burst_interval))
		Kind.SPIRAL:
			var step_time: float = duration / float(count)
			for i: int in count:
				for arm: int in maxi(arms, 1):
					var angle: float = deg_to_rad(start_angle_degrees + rotation_step_degrees * float(i)) \
							+ TAU * float(arm) / float(maxi(arms, 1))
					shots.append(_shot(origin, angle, float(i) * step_time))
		Kind.RAIN:
			for i: int in count:
				var x: float = target.x + rng.randf_range(-rain_width * 0.5, rain_width * 0.5)
				var rain_shot: Dictionary = _shot(Vector2(x, target.y - rain_height), PI * 0.5, rng.randf_range(0.0, duration))
				rain_shot["absolute"] = true
				shots.append(rain_shot)
		Kind.WAVE:
			for i: int in count:
				var wave_shot: Dictionary = _shot(origin, aim, float(i) * burst_interval)
				wave_shot["wave_amplitude"] = wave_amplitude
				wave_shot["wave_frequency"] = wave_frequency
				wave_shot["wave_phase"] = PI * float(i % 2)
				shots.append(wave_shot)
	return shots


func _shot(position: Vector2, angle: float, delay: float) -> Dictionary:
	return {
		"delay": delay,
		"position": position,
		"direction": Vector2.from_angle(angle),
		"speed": bullet_speed,
		"damage": bullet_damage,
		"lifetime": bullet_lifetime,
		"absolute": false,
		"wave_amplitude": 0.0,
		"wave_frequency": 0.0,
		"wave_phase": 0.0,
	}
