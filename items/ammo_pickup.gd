class_name AmmoPickup
extends FallingPickup
## Ammo box: +1 magazine for each weapon with reserve ammo.

static func create(world_position: Vector2) -> AmmoPickup:
	var pickup: AmmoPickup = AmmoPickup.new()
	pickup.position = world_position
	return pickup


func _collect(player_node: Player) -> void:
	player_node.weapons.give_ammo_pack()
	AudioManager.play_sfx(&"pickup", -4.0)


func _draw_item() -> void:
	var box: PackedVector2Array = DoodleDraw.rect_points(Rect2(-10.0, -8.0, 20.0, 16.0))
	DoodleDraw.shape(self, box, Color(0.62, 0.45, 0.25), DoodleDraw.OUTLINE_COLOR, 2.0, 0.5, 11)
	for i: int in 3:
		DoodleDraw.line(self, Vector2(-5.0 + 5.0 * float(i), -3.0), Vector2(-5.0 + 5.0 * float(i), 4.0), Color(0.95, 0.8, 0.3), 3.0, 0.2, 12 + i)
