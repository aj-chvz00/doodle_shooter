class_name BurnComponent
extends Node2D
## Quemadura: daño en el tiempo sobre un HurtboxComponent. Se crea sola con
## HurtboxComponent.apply_burn(). Respeta la resistencia al fuego y dibuja llamitas.

const FLAME_Y: float = -28.0
const FLAME_HEIGHT: float = 18.0
const FLAME_WIDTH: float = 11.0
const ANIM_FPS: float = 8.0

var hurtbox: HurtboxComponent
var dps: float = 0.0
var time_left: float = 0.0

var _accumulated: float = 0.0
var _last_step: int = -1


func ignite(new_dps: float, duration: float) -> void:
	dps = maxf(dps, new_dps)
	time_left = maxf(time_left, duration)


func _process(delta: float) -> void:
	if hurtbox == null or hurtbox.health == null or hurtbox.health.is_dead:
		queue_free()
		return
	time_left -= delta
	_accumulated += dps * hurtbox.get_multiplier(DamageTypes.Type.FIRE) * delta
	if _accumulated >= 1.0:
		var amount: int = int(_accumulated)
		_accumulated -= float(amount)
		hurtbox.receive_burn(amount)
	if time_left <= 0.0:
		queue_free()
		return
	var step: int = floori(float(Time.get_ticks_msec()) / 1000.0 * ANIM_FPS)
	if step != _last_step:
		_last_step = step
		queue_redraw()


func _draw() -> void:
	DoodleShapes.draw_flame(self, Vector2(-7.0, FLAME_Y), FLAME_HEIGHT, FLAME_WIDTH, _last_step * 3 + 1)
	DoodleShapes.draw_flame(self, Vector2(6.0, FLAME_Y + 4.0), FLAME_HEIGHT * 0.8, FLAME_WIDTH, _last_step * 5 + 2)
