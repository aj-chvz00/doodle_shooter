class_name VelocityComponent
extends Node
## Movimiento reutilizable para CharacterBody2D: aceleración, fricción, gravedad.
## El dueño llama a sus métodos desde _physics_process (o desde un State).

@export var max_speed: float = 300.0
@export var acceleration: float = 2400.0
@export var friction: float = 2000.0
## Fracción de control en el aire (1 = igual que en suelo).
@export_range(0.0, 1.0) var air_control: float = 0.6
@export var gravity: float = 1800.0
@export var max_fall_speed: float = 1400.0
## Modificado por powerups (velocidad) o armas pesadas (minigun).
var speed_multiplier: float = 1.0


## Movimiento horizontal con aceleración/fricción. direction: -1..1
func move_horizontal(body: CharacterBody2D, direction: float, delta: float) -> void:
	var control: float = 1.0 if body.is_on_floor() else air_control
	if absf(direction) > 0.01:
		var target: float = direction * max_speed * speed_multiplier
		body.velocity.x = move_toward(body.velocity.x, target, acceleration * control * delta)
	else:
		body.velocity.x = move_toward(body.velocity.x, 0.0, friction * control * delta)


func apply_gravity(body: CharacterBody2D, delta: float, scale: float = 1.0) -> void:
	if body.is_on_floor():
		return
	body.velocity.y = minf(body.velocity.y + gravity * scale * delta, max_fall_speed)


## Movimiento libre (enemigos voladores, avioneta). direction normalizado.
func move_free(body: CharacterBody2D, direction: Vector2, delta: float) -> void:
	if direction.length() > 0.01:
		var target: Vector2 = direction.normalized() * max_speed * speed_multiplier
		body.velocity = body.velocity.move_toward(target, acceleration * delta)
	else:
		body.velocity = body.velocity.move_toward(Vector2.ZERO, friction * delta)
