class_name HitHeart
extends Node2D
## Doodled heart that marks the player's real hitbox during the dash
## and i-frames, to make dodging bullets easier (Undertale style).

const HEART_SIZE: float = 9.0
const FILL: Color = Color(1.0, 0.25, 0.3)
const OUTLINE: Color = Color(0.5, 0.05, 0.1)


func _draw() -> void:
	DoodleShapes.draw_heart(self, Vector2.ZERO, HEART_SIZE, FILL, OUTLINE, 5)
