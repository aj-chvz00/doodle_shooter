class_name WeaponData
extends Resource
## Datos de un arma. El WeaponHandler (Parte 4) lee todo desde aquí.

enum Slot { PRIMARY, SECONDARY, THROWABLE }
enum FireMode { SEMI, AUTO, BURST, EXPLOSIVE, CONTINUOUS, THROWN }

# Ids válidos de projectile_kind (los implementa la Parte 4)
const PROJ_BULLET: StringName = &"bullet"
const PROJ_ROCKET: StringName = &"rocket"
const PROJ_FLAME: StringName = &"flame"
const PROJ_GRENADE: StringName = &"grenade"
const PROJ_MOLOTOV: StringName = &"molotov"

@export_group("Identidad")
@export var id: StringName = &""
@export var display_name: String = ""
@export var slot: Slot = Slot.PRIMARY
## Id del dibujo procedural en DoodleShapes (ej. "ak47", "minigun").
@export var sprite_kind: StringName = &""
@export var sprite_size: Vector2 = Vector2(64.0, 24.0)
## Boca del cañón respecto a la mano (origen del sprite, que apunta a +X).
@export var muzzle_offset: Vector2 = Vector2(32.0, 0.0)
@export var price: int = 0
@export var unlocked_by_default: bool = false

@export_group("Disparo")
@export var fire_mode: FireMode = FireMode.SEMI
@export var damage: int = 10
@export var damage_type: DamageTypes.Type = DamageTypes.Type.BULLET
## Disparos por segundo.
@export var fire_rate: float = 4.0
@export var bullet_speed: float = 900.0
@export var bullet_lifetime: float = 1.2
@export var spread_degrees: float = 2.0
@export var pellets: int = 1
@export var burst_count: int = 3
@export var burst_interval: float = 0.06
@export var recoil: float = 40.0

@export_group("Munición")
@export var magazine_size: int = 12
@export var reserve_ammo: int = 60
@export var reload_time: float = 1.2
@export var infinite_ammo: bool = false

@export_group("Especiales")
## Tiempo de giro previo al disparar (minigun).
@export var windup_time: float = 0.0
## Multiplicador de velocidad del jugador mientras la usa/dispara.
@export var move_speed_multiplier: float = 1.0
@export var explosion_radius: float = 0.0
@export var fuse_time: float = 0.0
@export var burn_dps: float = 0.0
@export var burn_duration: float = 0.0
@export var zone_duration: float = 0.0
@export var arc_gravity: float = 900.0

@export_group("Presentación")
@export var projectile_kind: StringName = PROJ_BULLET
@export var sfx_id: StringName = &"shoot"
@export var projectile_scene: PackedScene


func shot_interval() -> float:
	return 1.0 / maxf(fire_rate, 0.01)
