class_name HealthPickup
extends FallingPickup
## Heart: restores health. Not collected at full health (waits until you need it).

const HEAL_AMOUNT: int = Balance.HEALTH_PICKUP_AMOUNT


static func create(world_position: Vector2) -> HealthPickup:
	var pickup: HealthPickup = HealthPickup.new()
	pickup.position = world_position
	return pickup


func _can_collect(player_node: Player) -> bool:
	return player_node.health.current_health < player_node.health.max_health


func _collect(player_node: Player) -> void:
	player_node.health.heal(HEAL_AMOUNT)
	AudioManager.play_sfx(&"pickup", -2.0, 1.3)


func _draw_item() -> void:
	DoodleShapes.draw_heart(self, Vector2.ZERO, 10.0, Color(1.0, 0.25, 0.3), Color(0.5, 0.05, 0.1), 21)
