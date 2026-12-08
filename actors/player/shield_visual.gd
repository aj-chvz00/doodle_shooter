class_name ShieldVisual
extends Node2D
## Burbuja de papel alrededor del jugador mientras le queden golpes de escudo.
## Muestra un punto por cada golpe restante.

const RADIUS: float = 34.0
const PIP_RADIUS: float = 3.0
const PIP_SPACING: float = 10.0
const ANIM_FPS: float = 8.0

var player: Player

var _last_hits: int = -1
var _last_step: int = -1


func _process(_delta: float) -> void:
	if player == null:
		return
	var hits: int = player.hurtbox.shield_hits
	var step: int = floori(float(Time.get_ticks_msec()) / 1000.0 * ANIM_FPS)
	if hits != _last_hits or (hits > 0 and step != _last_step):
		_last_hits = hits
		_last_step = step
		queue_redraw()


func _draw() -> void:
	if player == null or player.hurtbox.shield_hits <= 0:
		return
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(RADIUS, RADIUS * 1.15), Color(0.5, 0.85, 1.0, 0.18),
			Color(0.2, 0.55, 0.9, 0.9), 2.6, 1.2, 801 + _last_step)
	var hits: int = player.hurtbox.shield_hits
	for i: int in hits:
		var x: float = (float(i) - float(hits - 1) * 0.5) * PIP_SPACING
		draw_circle(Vector2(x, -RADIUS * 1.15 - 6.0), PIP_RADIUS, Color(0.2, 0.55, 0.9))
