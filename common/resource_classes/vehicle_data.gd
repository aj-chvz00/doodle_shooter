class_name VehicleData
extends Resource
## Datos de un vehículo montable.

enum Kind { GROUND, AIR }

@export var id: StringName = &""
@export var display_name: String = ""
@export var kind: Kind = Kind.GROUND
@export var max_health: int = 120
@export var max_speed: float = 380.0
@export var acceleration: float = 900.0
@export var friction: float = 700.0
@export var jump_velocity: float = 0.0
@export var size: Vector2 = Vector2(150.0, 60.0)
## Arma montada (torreta o ametralladora frontal).
@export var weapon: WeaponData
## Si true, el arma apunta libremente al ratón/joystick (torreta).
@export var aimable_turret: bool = true
@export var explosion_radius: float = 140.0
@export var explosion_damage: int = 40
@export var body_color: Color = Color(0.4, 0.6, 0.3)
@export var sprite_kind: StringName = &""
