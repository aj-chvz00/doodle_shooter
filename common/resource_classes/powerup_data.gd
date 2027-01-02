class_name PowerupData
extends Resource
## Collectible temporary powerup. PowerupManager (Part 6) applies the effect.

enum Effect {
	SHIELD, FIRE_RATE, DAMAGE, SPEED_JUMP, MAGNET,
	INFINITE_AMMO, SLOW_TIME, INVINCIBLE, INFINITE_ENERGY, DOUBLE_SHIELD,
}

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var effect: Effect = Effect.SHIELD
## Duration in seconds (for the shield, max time before expiring).
@export var duration: float = 10.0
## Effect value: shield percent, multiplier, time scale...
@export var value: float = 2.0
@export var color: Color = Color(0.9, 0.8, 0.2)
## Procedural icon drawing.
@export var icon_kind: StringName = &""
