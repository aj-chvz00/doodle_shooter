class_name EnemyData
extends Resource
## Datos de un enemigo: vida, movimiento, arma, resistencias y botín.

@export_group("Identidad")
@export var id: StringName = &""
@export var display_name: String = ""
## Comportamiento/variante: matón, francotirador, escopetero, pesado...
@export var variant: StringName = &"maton"
@export var body_color: Color = Color(0.85, 0.35, 0.35)
@export var body_scale: float = 1.0

@export_group("Estadísticas")
@export var max_health: int = 30
@export var move_speed: float = 80.0
@export var detect_range: float = 600.0
@export var attack_range: float = 450.0
@export var attack_cooldown: float = 1.6
## Tiempo de aviso visual antes de atacar (telegrafía).
@export var telegraph_time: float = 0.4
@export var contact_damage: int = 1
@export var flying: bool = false
## Pausa tras atacar antes de volver a decidir.
@export var recover_time: float = 0.4
## Distancia que recorre al patrullar desde su punto de origen.
@export var patrol_range: float = 160.0
@export var patrols: bool = true
## Si el jugador se acerca más que esto, huye (0 = nunca huye).
@export var min_distance: float = 0.0
## Si true avanza hacia el jugador hasta estar a distancia de ataque.
@export var approaches: bool = true

@export_group("Armamento")
## Weapon carried and fired through ProjectileSpawner (same model as the player's).
@export var weapon: WeaponData
## Bullet-hell patterns (drones, mini-bosses, bosses). When empty the enemy fires its weapon.
@export var patterns: Array[Resource] = []

@export_group("Resistencias (1 = normal, <1 resiste, >1 débil)")
@export var resist_bullet: float = 1.0
@export var resist_explosion: float = 1.0
@export var resist_fire: float = 1.0

@export_group("Recompensa")
@export var coin_reward: int = 3
@export var score: int = 100
## Chance (0-1) that the carried weapon drops on death. Picked up automatically.
@export_range(0.0, 1.0) var weapon_drop_chance: float = 1.0
## Cada entrada: {"id": StringName, "chance": 0.0-1.0}
@export var drop_table: Array[Dictionary] = []


func damage_multiplier(type: DamageTypes.Type) -> float:
	match type:
		DamageTypes.Type.EXPLOSION: return resist_explosion
		DamageTypes.Type.FIRE: return resist_fire
		_: return resist_bullet
