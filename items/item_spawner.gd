class_name ItemSpawner
extends RefCounted
## Creates the collectible matching an id from DropComponent / a level:
## "coin", "ammo", "health", "energy", "powerup_<id>" (e.g. "powerup_shield") and
## "weapon_<id>" (e.g. "weapon_ak47": a dropped weapon, picked up automatically,
## it pops up, falls and rests on the floor).
## Returns null for an unknown id. Add the result with add_child.call_deferred().

const POWERUP_PREFIX: String = "powerup_"
const WEAPON_PREFIX: String = "weapon_"
const WEAPON_DROP_LIFETIME: float = 25.0
const WEAPON_POP_SPEED: float = 280.0
const WEAPON_POP_SIDE_SPEED: float = 120.0


static func create(item_id: StringName, world_position: Vector2) -> Node2D:
	match item_id:
		&"coin":
			return Coin.create(world_position)
		&"ammo":
			return AmmoPickup.create(world_position)
		&"health":
			return HealthPickup.create(world_position)
		&"energy":
			return EnergyPickup.create(world_position)
	var text: String = String(item_id)
	if text.begins_with(POWERUP_PREFIX):
		return PowerupPickup.create(StringName(text.trim_prefix(POWERUP_PREFIX)), world_position)
	if text.begins_with(WEAPON_PREFIX):
		var pickup: WeaponPickup = WeaponPickup.create(StringName(text.trim_prefix(WEAPON_PREFIX)), world_position, true, true)
		pickup.lifetime = WEAPON_DROP_LIFETIME
		pickup.initial_velocity = Vector2(randf_range(-WEAPON_POP_SIDE_SPEED, WEAPON_POP_SIDE_SPEED),
				-WEAPON_POP_SPEED * randf_range(0.7, 1.0))
		return pickup
	return null
