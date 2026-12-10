class_name Bullet
extends Node2D
## Standard weapon bullet: a fast ink tracer. Player and enemy weapons fire the SAME
## bullet (same look, same hitbox shape); only the collision team changes.
## The orange "red ball" look belongs exclusively to EnemyBullet (bullet-hell patterns
## and obstacles). Destroyed on hitting a hurtbox or the world.

const TRACER_LENGTH: float = 14.0
const TRACER_WIDTH: float = 3.0
const HITBOX_THICKNESS: float = 6.0
const MIN_HITBOX_LENGTH: float = 12.0
const HITBOX_LENGTH_FACTOR: float = 1.5  # Covers 1.5 frames of travel (prevents tunnelling)
const PHYSICS_FPS: float = 60.0
const HITBOX_TAIL_OFFSET: float = 4.0
const TRACER_COLOR: Color = Color(0.1, 0.1, 0.15)

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 1.0
var damage: int = 1
var damage_type: DamageTypes.Type = DamageTypes.Type.BULLET
var from_player: bool = true
var hitbox: HitboxComponent


func setup(weapon: WeaponData, direction: Vector2, final_damage: int, player_owned: bool = true) -> void:
	velocity = direction.normalized() * weapon.bullet_speed
	lifetime = weapon.bullet_lifetime
	damage = final_damage
	damage_type = weapon.damage_type
	from_player = player_owned
	rotation = direction.angle()


func _ready() -> void:
	# Enemy-team bullets can be cleared in bulk (boss phase change, player respawn)
	if not from_player:
		add_to_group("enemy_bullets")
	hitbox = HitboxComponent.new()
	hitbox.damage = damage
	hitbox.damage_type = damage_type
	hitbox.collision_layer = Layers.PLAYER_PROJECTILE if from_player else Layers.ENEMY_PROJECTILE
	hitbox.collision_mask = (Layers.ENEMY if from_player else Layers.PLAYER) | Layers.WORLD
	var length: float = maxf(MIN_HITBOX_LENGTH, velocity.length() / PHYSICS_FPS * HITBOX_LENGTH_FACTOR)
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = Vector2(length, HITBOX_THICKNESS)
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = box
	collider.position = Vector2(-length * 0.5 + HITBOX_TAIL_OFFSET, 0.0)
	hitbox.add_child(collider)
	add_child(hitbox)
	hitbox.hit_landed.connect(_on_hit_landed)
	hitbox.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_hit_landed(_hurtbox: HurtboxComponent, _applied: int) -> void:
	queue_free()


func _on_body_entered(_body: Node2D) -> void:
	queue_free()


func _draw() -> void:
	draw_line(Vector2(-TRACER_LENGTH, 0.0), Vector2.ZERO, TRACER_COLOR, TRACER_WIDTH, true)
	draw_circle(Vector2.ZERO, TRACER_WIDTH * 0.7, TRACER_COLOR)
