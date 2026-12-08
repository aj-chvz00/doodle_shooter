class_name PowerupData
extends Resource
## Powerup temporal recogible. PowerupManager (Parte 6) aplica el efecto.

enum Effect {
	SHIELD, FIRE_RATE, DAMAGE, SPEED_JUMP, MAGNET,
	INFINITE_AMMO, SLOW_TIME, INVINCIBLE, DOUBLE_JUMP,
}

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var effect: Effect = Effect.SHIELD
## Duración en segundos (en escudo, tiempo máximo antes de expirar).
@export var duration: float = 10.0
## Valor del efecto: golpes del escudo, multiplicador, escala de tiempo...
@export var value: float = 2.0
@export var color: Color = Color(0.9, 0.8, 0.2)
## Dibujo procedural del icono.
@export var icon_kind: StringName = &""
