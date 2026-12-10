class_name WeaponPickup
extends Area2D
## Weapon lying in the world with simple physics: it falls, bounces off the floor and
## walls, slides to a stop and rests flat on the ground. Picking it up only STORES it
## in the weapon wheel (it never changes the weapon you are holding). No name label.
## Origin = the weapon's center. Weapons placed by a level start a few pixels above
## the floor and settle; weapons dropped by enemies pop up with `initial_velocity`.

const PICKUP_RADIUS: float = 34.0
const GRAVITY: float = 1500.0
const MAX_FALL_SPEED: float = 900.0
const REST_HEIGHT: float = 12.0  # Center height above the floor when resting
const CEILING_REACH: float = 8.0
const HALF_WIDTH: float = 14.0  # Wall collision half-extent
const SPAWN_LIFT: float = 20.0
const BOUNCE: float = 0.35
const BOUNCE_MIN_SPEED: float = 110.0
const WALL_BOUNCE: float = 0.4
const BOUNCE_SIDE_KEPT: float = 0.7  # Horizontal speed kept after a floor bounce
const SLIDE_FRICTION: float = 520.0
const STOP_SPEED: float = 1.0
const SETTLE_RATE: float = 12.0  # How fast the weapon rotates flat when landing
const MAX_SPIN: float = 7.0
const FLOOR_PROBE: float = 4.0
const FALL_LIMIT_Y: float = 3000.0
const SHADOW_COLOR: Color = Color(0.0, 0.0, 0.0, 0.12)
const PROMPT_COLOR: Color = Color(0.1, 0.12, 0.3)
const PROMPT_FONT_SIZE: int = 16
const BLINK_TIME: float = 4.0
const BLINK_SPEED: float = 10.0
const BOUNCE_SFX_VOLUME: float = -16.0

var weapon_id: StringName = &""
## true = picked up by touching it; false = the player must press "interact".
var auto_pickup: bool = false
## true = disappears when picked up; false = reusable display stand.
var consumable: bool = true
## > 0 = disappears after this many seconds (dropped weapons). 0 = permanent.
var lifetime: float = 0.0
## Launch velocity at spawn (enemy drops pop up and sideways).
var initial_velocity: Vector2 = Vector2.ZERO

var _data: WeaponData
var _player: Player
var _velocity: Vector2 = Vector2.ZERO
var _spin: float = 0.0
var _visual_rotation: float = 0.0
var _grounded: bool = false
var _resting: bool = false
var _age: float = 0.0


static func create(id: StringName, world_position: Vector2, auto: bool = false, one_use: bool = true) -> WeaponPickup:
	var pickup: WeaponPickup = WeaponPickup.new()
	pickup.weapon_id = id
	pickup.position = world_position
	pickup.auto_pickup = auto
	pickup.consumable = one_use
	return pickup


func _ready() -> void:
	_data = GameManager.get_weapon(weapon_id)
	if _data == null:
		push_warning("WeaponPickup: unknown weapon '%s'" % weapon_id)
		queue_free()
		return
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
	# Start slightly above the floor so the first ray never begins inside it
	position.y -= SPAWN_LIFT
	_velocity = initial_velocity
	if initial_velocity != Vector2.ZERO:
		_spin = randf_range(-MAX_SPIN, MAX_SPIN)


# ------------------------------------------------------------ Physics
func _physics_process(delta: float) -> void:
	if _resting:
		return
	if _grounded:
		_slide(delta)
		return
	_velocity.y = minf(_velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	_visual_rotation += _spin * delta
	_move_x(delta)
	_move_y(delta)
	if global_position.y > FALL_LIMIT_Y:
		queue_free()


func _slide(delta: float) -> void:
	_velocity.x = move_toward(_velocity.x, 0.0, SLIDE_FRICTION * delta)
	_move_x(delta)
	if not _has_floor():
		_grounded = false  # Slid off an edge
	elif absf(_velocity.x) < STOP_SPEED:
		_velocity = Vector2.ZERO
		_resting = true


func _move_x(delta: float) -> void:
	var step: float = _velocity.x * delta
	if absf(step) < 0.001:
		return
	var direction: float = signf(step)
	var hit: Dictionary = _raycast(global_position, global_position + Vector2(step + direction * HALF_WIDTH, 0.0))
	if hit.is_empty():
		global_position.x += step
		return
	global_position.x = (hit["position"] as Vector2).x - direction * HALF_WIDTH
	_velocity.x = -_velocity.x * WALL_BOUNCE
	_spin = -_spin * WALL_BOUNCE


func _move_y(delta: float) -> void:
	var step: float = _velocity.y * delta
	if step >= 0.0:
		var hit: Dictionary = _raycast(global_position, global_position + Vector2(0.0, step + REST_HEIGHT))
		if hit.is_empty():
			global_position.y += step
			return
		global_position.y = (hit["position"] as Vector2).y - REST_HEIGHT
		_land()
	else:
		var hit_up: Dictionary = _raycast(global_position, global_position + Vector2(0.0, step - CEILING_REACH))
		if hit_up.is_empty():
			global_position.y += step
			return
		global_position.y = (hit_up["position"] as Vector2).y + CEILING_REACH
		_velocity.y = 0.0


func _land() -> void:
	if _velocity.y > BOUNCE_MIN_SPEED:
		_velocity.y = -_velocity.y * BOUNCE
		_velocity.x *= BOUNCE_SIDE_KEPT
		_spin *= 0.5
		AudioManager.play_sfx(&"click", BOUNCE_SFX_VOLUME, 0.7)
		return
	_velocity.y = 0.0
	_spin = 0.0
	_grounded = true


func _has_floor() -> bool:
	return not _raycast(global_position, global_position + Vector2(0.0, REST_HEIGHT + FLOOR_PROBE)).is_empty()


func _raycast(from: Vector2, to: Vector2) -> Dictionary:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, to, Layers.WORLD)
	return get_world_2d().direct_space_state.intersect_ray(query)


# ------------------------------------------------------------ Pickup
func _process(delta: float) -> void:
	_age += delta
	if lifetime > 0.0:
		var remaining: float = lifetime - _age
		if remaining <= 0.0:
			queue_free()
			return
		modulate.a = 0.4 + 0.6 * absf(sin(_age * BLINK_SPEED)) if remaining < BLINK_TIME else 1.0
	if _grounded or _resting:
		# Lie flat on the ground (shortest way to rotation 0)
		_visual_rotation = lerp_angle(_visual_rotation, 0.0, clampf(SETTLE_RATE * delta, 0.0, 1.0))
	if _player != null and not auto_pickup and Input.is_action_just_pressed("interact"):
		_collect()
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null:
		return
	_player = player
	if auto_pickup:
		_collect()


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null


## Stores the weapon in the wheel. Never changes the weapon the player is holding.
func _collect() -> void:
	if _player == null or _data == null:
		return
	_player.weapons.give_weapon(_data)
	AudioManager.play_sfx(&"pickup")
	if consumable:
		queue_free()


# ------------------------------------------------------------ Drawing
func _draw() -> void:
	if _data == null:
		return
	var width: float = _data.sprite_size.x
	if _grounded or _resting:
		DoodleDraw.ellipse(self, Vector2(0.0, REST_HEIGHT), Vector2(width * 0.35, 3.0), SHADOW_COLOR,
				Color(0.0, 0.0, 0.0, 0.0), 1.0, 0.5, 5)
	# Draw the sprite centered on the origin and rotated around its center
	var center_offset: Vector2 = Vector2(width * 0.3, -4.0)
	var hand: Vector2 = (-center_offset).rotated(_visual_rotation)
	DoodleShapes.draw_weapon(self, _data.sprite_kind, _data.sprite_size, hand, 7, _visual_rotation)
	if _player != null and not auto_pickup:
		draw_string(ThemeDB.fallback_font, Vector2(-30.0, -REST_HEIGHT - 22.0), "[E]",
				HORIZONTAL_ALIGNMENT_CENTER, 60.0, PROMPT_FONT_SIZE, PROMPT_COLOR)
