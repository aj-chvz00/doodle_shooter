class_name EnergyPickup
extends FallingPickup
## Yellow lightning bolt: restores energy. Not collected at full energy (waits until needed).

const ENERGY_COLOR: Color = Color(1.0, 0.85, 0.15)
const ENERGY_OUTLINE: Color = Color(0.55, 0.4, 0.0)
const BOLT_SIZE: float = 11.0


static func create(world_position: Vector2) -> EnergyPickup:
	var pickup: EnergyPickup = EnergyPickup.new()
	pickup.position = world_position
	return pickup


func _can_collect(player_node: Player) -> bool:
	return player_node.energy.current_energy < player_node.energy.max_energy


func _collect(player_node: Player) -> void:
	player_node.energy.restore(Balance.ENERGY_PICKUP_AMOUNT)
	AudioManager.play_sfx(&"pickup", -2.0, 1.6)


func _draw_item() -> void:
	DoodleShapes.draw_bolt(self, Vector2.ZERO, BOLT_SIZE, ENERGY_COLOR, ENERGY_OUTLINE, 22)
