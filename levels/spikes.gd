class_name Spikes
extends Node2D
## Spikes: periodic damage to the player (and their vehicle). Origin = left corner
## of the base. Reusable in any level.

const HEIGHT: float = 22.0
const TICK: float = 0.5
const TOOTH_WIDTH: float = 20.0

var width: float = 100.0
var damage: int = Balance.SPIKE_DAMAGE


static func create(world_position: Vector2, spike_width: float = 100.0) -> Spikes:
	var spikes: Spikes = Spikes.new()
	spikes.position = world_position
	spikes.width = spike_width
	return spikes


func _ready() -> void:
	add_to_group("hazards")
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = damage
	hitbox.source_kind = DamageSource.OBSTACLE
	hitbox.tick_interval = TICK
	hitbox.collision_layer = 0
	hitbox.collision_mask = Layers.PLAYER
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(width, HEIGHT)
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	collider.position = Vector2(width * 0.5, -HEIGHT * 0.5)
	hitbox.add_child(collider)
	add_child(hitbox)
	material = DoodleDraw.shared_boil_material()


func _draw() -> void:
	var count: int = maxi(1, int(width / TOOTH_WIDTH))
	var step: float = width / float(count)
	for i: int in count:
		var x: float = step * float(i)
		var tooth: PackedVector2Array = PackedVector2Array([
			Vector2(x, 0.0), Vector2(x + step * 0.5, -HEIGHT), Vector2(x + step, 0.0)])
		DoodleDraw.shape(self, tooth, Color(0.9, 0.35, 0.3), Color(0.35, 0.05, 0.05), 2.2, 0.8, 900 + i)
