class_name Rocket
extends Node2D
## Rocket: accelerates, leaves a smoke trail and explodes on touching an enemy or the world
## (or when its lifetime runs out). Damage is dealt by the Explosion (area, EXPLOSION type).

const START_SPEED_FACTOR: float = 0.5
const ACCEL_TIME: float = 0.35
const HITBOX_RADIUS: float = 8.0
const SMOKE_INTERVAL: float = 0.03
const SMOKE_LIFETIME: float = 0.6
const SMOKE_MAX: int = 24
const SMOKE_START_RADIUS: float = 4.0
const SMOKE_GROWTH: float = 8.0

var direction: Vector2 = Vector2.RIGHT
var full_speed: float = 650.0
var lifetime: float = 2.0
var damage: int = 60
var explosion_radius: float = 130.0
var from_player: bool = true

var _age: float = 0.0
var _smoke_timer: float = 0.0
var _smoke_positions: PackedVector2Array = PackedVector2Array()
var _smoke_ages: PackedFloat32Array = PackedFloat32Array()
var _exploded: bool = false


func setup(weapon: WeaponData, aim: Vector2, final_damage: int, player_owned: bool = true) -> void:
	direction = aim.normalized()
	full_speed = weapon.bullet_speed
	lifetime = weapon.bullet_lifetime
	damage = final_damage
	explosion_radius = weapon.explosion_radius
	from_player = player_owned
	rotation = direction.angle()


func _ready() -> void:
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = 0  # Damage is dealt by the explosion
	hitbox.collision_layer = Layers.PLAYER_PROJECTILE if from_player else Layers.ENEMY_PROJECTILE
	hitbox.collision_mask = (Layers.ENEMY if from_player else Layers.PLAYER) | Layers.WORLD
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = HITBOX_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	hitbox.add_child(collider)
	add_child(hitbox)
	hitbox.area_entered.connect(_on_area_entered)
	hitbox.body_entered.connect(_on_body_entered)
	material = DoodleDraw.shared_boil_material()


func _physics_process(delta: float) -> void:
	_age += delta
	var speed: float = lerpf(full_speed * START_SPEED_FACTOR, full_speed, clampf(_age / ACCEL_TIME, 0.0, 1.0))
	position += direction * speed * delta
	_update_smoke(delta)
	if _age >= lifetime:
		_explode()
	queue_redraw()


func _update_smoke(delta: float) -> void:
	for i: int in range(_smoke_ages.size() - 1, -1, -1):
		_smoke_ages[i] += delta
		if _smoke_ages[i] >= SMOKE_LIFETIME:
			_smoke_ages.remove_at(i)
			_smoke_positions.remove_at(i)
	_smoke_timer -= delta
	if _smoke_timer <= 0.0 and _smoke_ages.size() < SMOKE_MAX:
		_smoke_timer = SMOKE_INTERVAL
		_smoke_positions.append(global_position - direction * 18.0)
		_smoke_ages.append(0.0)


func _on_area_entered(area: Area2D) -> void:
	if area is HurtboxComponent:
		_explode()


func _on_body_entered(_body: Node2D) -> void:
	_explode()


func _explode() -> void:
	if _exploded:
		return
	_exploded = true
	Explosion.spawn(get_parent(), global_position, explosion_radius, damage, from_player)
	queue_free()


func _draw() -> void:
	# Smoke in world coordinates
	draw_set_transform_matrix(global_transform.affine_inverse())
	for i: int in _smoke_ages.size():
		var t: float = _smoke_ages[i] / SMOKE_LIFETIME
		var radius: float = SMOKE_START_RADIUS + SMOKE_GROWTH * t
		draw_circle(_smoke_positions[i], radius, Color(0.6, 0.6, 0.6, 0.5 * (1.0 - t)))
	draw_set_transform_matrix(Transform2D.IDENTITY)
	# Rocket
	var body: PackedVector2Array = DoodleDraw.rect_points(Rect2(-14.0, -4.0, 22.0, 8.0))
	DoodleDraw.shape(self, body, DoodleShapes.METAL_COLOR, DoodleDraw.OUTLINE_COLOR, 2.0, 0.4, 61)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(8, -4), Vector2(18, 0), Vector2(8, 4)]), DoodleShapes.RED_COLOR, DoodleDraw.OUTLINE_COLOR, 2.0, 0.3, 62)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(-14, -4), Vector2(-20, -9), Vector2(-8, -4)]), DoodleShapes.DARK_COLOR, DoodleDraw.OUTLINE_COLOR, 1.6, 0.3, 63)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(-14, 4), Vector2(-20, 9), Vector2(-8, 4)]), DoodleShapes.DARK_COLOR, DoodleDraw.OUTLINE_COLOR, 1.6, 0.3, 64)
	var flame_seed: int = floori(_age * 16.0)
	# The flame trails backwards (base flame points up, rotated -90 degrees)
	draw_set_transform(Vector2(-14.0, 0.0), -PI / 2.0, Vector2.ONE)
	DoodleShapes.draw_flame(self, Vector2.ZERO, 14.0, 8.0, flame_seed)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
