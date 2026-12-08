class_name ItemSpawner
extends RefCounted
## Creates the pickup matching a DropComponent / level id:
## "coin", "ammo", "health" and "powerup_<id>" (e.g. "powerup_shield").
## Returns null if the id is unknown. Add it with add_child.call_deferred().

const POWERUP_PREFIX: String = "powerup_"


static func create(item_id: StringName, world_position: Vector2) -> Node2D:
	match item_id:
		&"coin":
			return Coin.create(world_position)
		&"ammo":
			return AmmoPickup.create(world_position)
		&"health":
			return HealthPickup.create(world_position)
	var text: String = String(item_id)
	if text.begins_with(POWERUP_PREFIX):
		return PowerupPickup.create(StringName(text.trim_prefix(POWERUP_PREFIX)), world_position)
	return null
