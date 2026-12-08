class_name Bullet
extends Node2D
## Bala. Del jugador: trazo de tinta rápido. Enemiga: círculo naranja visible,
## de hitbox pequeña, para poder esquivarla (estilo Undertale).
## Se destruye al impactar con un hurtbox o con el mundo.

const TRACER_LENGTH: float = 14.0
const TRACER_WIDTH: float = 3.0
const HITBOX_THICKNESS: float = 6.0
const MIN_HITBOX_LENGTH: float = 12.0
const HITBOX_LENGTH_FACTOR: float = 1.5  # Cubre el recorrido de 1.5 frames (evita atravesar)
const PHYSICS_FPS: float = 60.0
const HITBOX_TAIL_OFFSET: float = 4.0
const ENEMY_VISUAL_RADIUS: float = 6.0
const ENEMY_HITBOX_RADIUS: float = 4.0
const PLAYER_COLOR: Color = Color(0.1, 0.1, 0.15)
const ENEMY_COLOR: Color = Color(1.0, 0.45, 0.2)
const ENEMY_OUTLINE: Color = Color(0.45, 0.1, 0.05)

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
	hitbox = HitboxComponent.new()
	hitbox.damage = damage
	hitbox.damage_type = damage_type
	hitbox.collision_layer = Layers.PLAYER_PROJECTILE if from_player else Layers.ENEMY_PROJECTILE
	hitbox.collision_mask = (Layers.ENEMY if from_player else Layers.PLAYER) | Layers.WORLD
	var collider: CollisionShape2D = CollisionShape2D.new()
	if from_player:
		var length: float = maxf(MIN_HITBOX_LENGTH, velocity.length() / PHYSICS_FPS * HITBOX_LENGTH_FACTOR)
		var box: RectangleShape2D = RectangleShape2D.new()
		box.size = Vector2(length, HITBOX_THICKNESS)
		collider.shape = box
		collider.position = Vector2(-length * 0.5 + HITBOX_TAIL_OFFSET, 0.0)
	else:
		var circle: CircleShape2D = CircleShape2D.new()
		circle.radius = ENEMY_HITBOX_RADIUS
		collider.shape = circle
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
	if from_player:
		draw_line(Vector2(-TRACER_LENGTH, 0.0), Vector2.ZERO, PLAYER_COLOR, TRACER_WIDTH, true)
		draw_circle(Vector2.ZERO, TRACER_WIDTH * 0.7, PLAYER_COLOR)
	else:
		draw_circle(Vector2.ZERO, ENEMY_VISUAL_RADIUS, ENEMY_COLOR)
		draw_arc(Vector2.ZERO, ENEMY_VISUAL_RADIUS, 0.0, TAU, 16, ENEMY_OUTLINE, 2.0, true)
