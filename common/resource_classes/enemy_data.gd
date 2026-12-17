class_name EnemyData
extends Resource
## Enemy data: health, movement, weapon, resistances and loot.

@export_group("Identity")
@export var id: StringName = &""
@export var display_name: String = ""
## Behavior/variant: thug, sniper, shotgunner, heavy...
@export var variant: StringName = &"thug"
@export var body_color: Color = Color(0.85, 0.35, 0.35)
@export var body_scale: float = 1.0

@export_group("Stats")
@export var max_health: int = 30
@export var move_speed: float = 80.0
@export var detect_range: float = 600.0
@export var attack_range: float = 450.0
@export var attack_cooldown: float = 1.6
## Visual warning time before attacking (telegraph).
@export var telegraph_time: float = 0.4
@export var contact_damage: int = Balance.CONTACT_DAMAGE
@export var flying: bool = false
## Pause after attacking before deciding again.
@export var recover_time: float = 0.4
## Distance covered while patrolling from its origin point.
@export var patrol_range: float = 160.0
@export var patrols: bool = true
## If the player gets closer than this, it flees (0 = never flees).
@export var min_distance: float = 0.0
## If true, advances toward the player until in attack range.
@export var approaches: bool = true

@export_group("Armament")
## Weapon carried and fired through ProjectileSpawner (same model as the player's).
@export var weapon: WeaponData
## Bullet-hell patterns (drones, mini-bosses, bosses). When empty the enemy fires its weapon.
@export var patterns: Array[Resource] = []

@export_group("Resistances (1 = normal, <1 resists, >1 weak)")
@export var resist_bullet: float = 1.0
@export var resist_explosion: float = 1.0
@export var resist_fire: float = 1.0

@export_group("Reward")
@export var coin_reward: int = 3
@export var score: int = 100
## Chance (0-1) that the carried weapon drops on death. Picked up automatically.
@export_range(0.0, 1.0) var weapon_drop_chance: float = 1.0
## Each entry: {"id": StringName, "chance": 0.0-1.0}
@export var drop_table: Array[Dictionary] = []


func damage_multiplier(type: DamageTypes.Type) -> float:
	match type:
		DamageTypes.Type.EXPLOSION: return resist_explosion
		DamageTypes.Type.FIRE: return resist_fire
		_: return resist_bullet
