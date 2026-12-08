class_name ThrownProjectile
extends CharacterBody2D
## Proyectil arrojadizo con arco (gravedad propia) que rebota en el mundo.
## - Granada: explota tras fuse_time.
## - Molotov: se rompe al tocar el mundo o a un enemigo y crea una FireZone.

const BODY_RADIUS: float = 7.0
const BOUNCE_DAMPING: float = 0.45
const FLOOR_NORMAL_Y: float = -0.7
const FLOOR_FRICTION: float = 0.85
const REST_SPEED: float = 60.0
const SPIN_SPEED: float = 9.0
const SENSOR_RADIUS: float = 9.0
const FLOOR_RAY_UP: float = 10.0
const FLOOR_RAY_DOWN: float = 160.0

var data: WeaponData
var damage: int = 1
var from_player: bool = true

var _fuse_left: float = 0.0
var _done: bool = false


func setup(weapon: WeaponData, launch_velocity: Vector2, final_damage: int, player_owned: bool = true) -> void:
	data = weapon
	velocity = launch_velocity
	damage = final_damage
	from_player = player_owned
	_fuse_left = weapon.fuse_time


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.WORLD
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = BODY_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	add_child(collider)
	if data.projectile_kind == WeaponData.PROJ_MOLOTOV:
		# Sensor: la botella se rompe también al tocar un enemigo
		var sensor: Area2D = Area2D.new()
		sensor.collision_layer = 0
		sensor.collision_mask = Layers.ENEMY if from_player else Layers.PLAYER
		var sensor_shape: CircleShape2D = CircleShape2D.new()
		sensor_shape.radius = SENSOR_RADIUS
		var sensor_collider: CollisionShape2D = CollisionShape2D.new()
		sensor_collider.shape = sensor_shape
		sensor.add_child(sensor_collider)
		add_child(sensor)
		sensor.area_entered.connect(_on_sensor_area_entered)
	material = DoodleDraw.shared_boil_material()
	queue_redraw()


func _physics_process(delta: float) -> void:
	if _done:
		return
	velocity.y += data.arc_gravity * delta
	var collision: KinematicCollision2D = move_and_collide(velocity * delta)
	rotation += SPIN_SPEED * signf(velocity.x) * delta
	if collision != null:
		if data.projectile_kind == WeaponData.PROJ_MOLOTOV:
			_shatter()
			return
		var normal: Vector2 = collision.get_normal()
		velocity = velocity.bounce(normal) * BOUNCE_DAMPING
		if normal.y < FLOOR_NORMAL_Y:
			velocity.x *= FLOOR_FRICTION
			if absf(velocity.y) < REST_SPEED:
				velocity.y = 0.0
	if data.projectile_kind == WeaponData.PROJ_GRENADE:
		_fuse_left -= delta
		if _fuse_left <= 0.0:
			_explode()


func _on_sensor_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		_shatter()


func _explode() -> void:
	if _done:
		return
	_done = true
	Explosion.spawn(get_parent(), global_position, data.explosion_radius, damage, from_player)
	queue_free()


func _shatter() -> void:
	if _done:
		return
	_done = true
	var pos: Vector2 = _find_floor(global_position)
	FireZone.spawn(get_parent(), pos, data.explosion_radius, data.zone_duration, damage,
			data.burn_dps, data.burn_duration, from_player)
	AudioManager.play_sfx(&"hit", 0.0, 0.8)
	queue_free()


# Baja hasta el suelo para que el fuego quede apoyado
func _find_floor(from: Vector2) -> Vector2:
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
			from + Vector2(0.0, -FLOOR_RAY_UP), from + Vector2(0.0, FLOOR_RAY_DOWN), Layers.WORLD)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return from
	return hit["position"] as Vector2


func _draw() -> void:
	if data != null and data.projectile_kind == WeaponData.PROJ_MOLOTOV:
		DoodleShapes.draw_weapon(self, data.sprite_kind, data.sprite_size, Vector2(-8.0, 0.0))
	elif data != null:
		DoodleShapes.draw_weapon(self, data.sprite_kind, data.sprite_size, Vector2(-6.0, 0.0))
