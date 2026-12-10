class_name FallingPickup
extends Area2D
## Item that hops on spawn, falls to the ground and is collected on touch (coins,
## ammo, health). Subclasses override _collect(), _draw_item() and,
## optionally, _can_collect() and _magnet_radius().

const GRAVITY: float = 1500.0
const POP_SPEED: float = 320.0
const POP_SIDE_SPEED: float = 120.0
const PICKUP_RADIUS: float = 16.0
const ITEM_RADIUS: float = 9.0
const GROUND_RAY_EXTRA: float = 4.0
const MAGNET_SPEED: float = 650.0
const ANIM_FPS: float = 8.0
const LIFETIME: float = 25.0
const CHEST_OFFSET: Vector2 = Vector2(0.0, -28.0)

var _velocity: Vector2 = Vector2.ZERO
var _at_rest: bool = false
var _age: float = 0.0
var _last_step: int = -1
var _player: Player
var _waiting: Player


func _ready() -> void:
	collision_layer = Layers.PICKUP
	collision_mask = Layers.PLAYER
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = PICKUP_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	add_child(collider)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	material = DoodleDraw.shared_boil_material()
	_velocity = Vector2(randf_range(-POP_SIDE_SPEED, POP_SIDE_SPEED), -POP_SPEED * randf_range(0.6, 1.0))


# ------------------------------------------------------------ Virtuals
func _can_collect(_player_node: Player) -> bool:
	return true


func _collect(_player_node: Player) -> void:
	pass


func _draw_item() -> void:
	pass


## Magnet radius (0 = no magnet).
func _magnet_radius() -> float:
	return 0.0


# ------------------------------------------------------------ Logic
func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= LIFETIME:
		queue_free()
		return
	if _waiting != null and is_instance_valid(_waiting) and _can_collect(_waiting):
		_finish(_waiting)
		return
	if _try_magnet(delta) or _at_rest:
		return
	_velocity.y += GRAVITY * delta
	var step: Vector2 = _velocity * delta
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
			global_position, global_position + step + Vector2(0.0, ITEM_RADIUS + GROUND_RAY_EXTRA), Layers.WORLD)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and _velocity.y > 0.0:
		global_position = (hit["position"] as Vector2) - Vector2(0.0, ITEM_RADIUS)
		_velocity = Vector2.ZERO
		_at_rest = true
	else:
		global_position += step


func _try_magnet(delta: float) -> bool:
	var radius: float = _magnet_radius()
	if radius <= 0.0:
		return false
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
	if _player == null or _player.is_dead:
		return false
	var target: Vector2 = _player.global_position + CHEST_OFFSET
	if global_position.distance_to(target) > radius:
		return false
	_at_rest = false
	global_position = global_position.move_toward(target, MAGNET_SPEED * delta)
	return true


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null:
		return
	if _can_collect(player):
		_finish(player)
	else:
		_waiting = player  # Will be collected as soon as possible (e.g. when health is full)


func _on_body_exited(body: Node2D) -> void:
	if body == _waiting:
		_waiting = null


func _finish(player: Player) -> void:
	_collect(player)
	queue_free()


func _process(_delta: float) -> void:
	var step: int = floori(float(Time.get_ticks_msec()) / 1000.0 * ANIM_FPS)
	if step != _last_step:
		_last_step = step
		queue_redraw()


func _draw() -> void:
	_draw_item()
