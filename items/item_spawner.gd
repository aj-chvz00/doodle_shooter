class_name ItemSpawner
extends RefCounted
## Crea el objeto recogible correspondiente a un id de DropComponent / nivel:
## "coin", "ammo", "health" y "powerup_<id>" (ej. "powerup_shield").
## Devuelve null si el id es desconocido. Añadirlo con add_child.call_deferred().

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
