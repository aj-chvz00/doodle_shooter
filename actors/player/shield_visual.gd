class_name ShieldVisual
extends Node2D
## Paper bubble around the player while the shield bar has points left.
## The bubble fades as the shield drains.

const RADIUS: float = 34.0
const ANIM_FPS: float = 8.0
const MIN_ALPHA: float = 0.35

var player: Player

var _last_shield: int = -1
var _last_step: int = -1


func _process(_delta: float) -> void:
	if player == null:
		return
	var points: int = player.shield.current_shield
	var step: int = floori(float(Time.get_ticks_msec()) / 1000.0 * ANIM_FPS)
	if points != _last_shield or (points > 0 and step != _last_step):
		_last_shield = points
		_last_step = step
		queue_redraw()


func _draw() -> void:
	if player == null or not player.shield.has_shield():
		return
	var strength: float = lerpf(MIN_ALPHA, 1.0, player.shield.get_ratio())
	var fill: Color = Color(0.5, 0.85, 1.0, 0.18 * strength)
	var line: Color = Color(0.2, 0.55, 0.9, 0.9 * strength)
	if player.shield.has_overcharge():
		fill = Color(0.8, 0.55, 1.0, 0.22 * strength)
		line = Color(0.55, 0.2, 0.85, 0.9 * strength)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(RADIUS, RADIUS * 1.15), fill, line, 2.6, 1.2, 801 + _last_step)
