class_name DropComponent
extends Node
## Loot on death. It instantiates nothing: it announces through Events.drop_requested
## and the level creates coins/items/weapons. Keeps the enemy decoupled.
## Enemies that carry a weapon also drop the real weapon (picked up automatically).

@export var coin_reward: int = 0
## Each entry: {"id": StringName, "chance": 0.0-1.0}
@export var drop_table: Array[Dictionary] = []
@export var scatter: float = 24.0
## Registered id of the weapon dropped on death ("" = none).
@export var weapon_drop_id: StringName = &""
@export_range(0.0, 1.0) var weapon_drop_chance: float = 1.0


func setup_from(data: EnemyData) -> void:
	coin_reward = data.coin_reward
	drop_table = data.drop_table
	weapon_drop_chance = data.weapon_drop_chance
	weapon_drop_id = _droppable_weapon_id(data.weapon)


func drop(world_position: Vector2) -> void:
	for i: int in coin_reward:
		var offset: Vector2 = Vector2(randf_range(-scatter, scatter), randf_range(-scatter, 0.0))
		Events.drop_requested.emit(&"coin", world_position + offset)
	for entry: Dictionary in drop_table:
		if randf() <= float(entry.get("chance", 0.0)):
			Events.drop_requested.emit(StringName(entry.get("id", &"")), world_position)


## Drops the carried weapon. `world_position` should be at the enemy's feet
## (weapon pickups hover above their origin).
func drop_weapon(world_position: Vector2) -> void:
	if weapon_drop_id == &"" or randf() > weapon_drop_chance:
		return
	Events.drop_requested.emit(StringName(ItemSpawner.WEAPON_PREFIX + String(weapon_drop_id)), world_position)


# Infinite-ammo weapons (the Beretta) are not dropped: the player always owns them
static func _droppable_weapon_id(weapon: WeaponData) -> StringName:
	if weapon == null or weapon.infinite_ammo:
		return &""
	return WeaponFactory.source_id(weapon)
