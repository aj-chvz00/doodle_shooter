class_name EnemyBullet
extends Node2D
## Bullet hell enemy bullet: large visible orange circle, moderate speed
## and a small hitbox (smaller than the drawing) so dodging feels fair.
## Can wave (wave pattern). The player's dash and i-frames pass through it.

const VISUAL_RADIUS: float = 7.0
const HITBOX_RADIUS: float = 4.0
const FILL_COLOR: Color = Color(1.0, 0.45, 0.2)
const OUTLINE_COLOR: Color = Color(0.45, 0.1, 0.05)
const CORE_COLOR: Color = Color(1.0, 0.9, 0.6)

var damage: int = 1
var lifetime: float = 4.0

var _direction: Vector2 = Vector2.RIGHT
var _speed: float = 300.0
var _wave_amplitude: float = 0.0
var _wave_frequency: float = 0.0
var _wave_phase: float = 0.0
var _origin: Vector2 = Vector2.ZERO
var _age: float = 0.0
var _initialized: bool = false


## Configures the bullet from a BulletPattern.compute_shots() dictionary.
func setup(shot: Dictionary) -> void:
	_direction = shot["direction"] as Vector2
	_speed = float(shot["speed"])
	damage = int(shot["damage"])
	lifetime = float(shot["lifetime"])
	_wave_amplitude = float(shot["wave_amplitude"])
	_wave_frequency = float(shot["wave_frequency"])
	_wave_phase = float(shot["wave_phase"])


func _ready() -> void:
	add_to_group("enemy_bullets")
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = damage
	hitbox.damage_type = DamageTypes.Type.BULLET
	hitbox.source_kind = DamageSource.PATTERN
	hitbox.collision_layer = Layers.ENEMY_PROJECTILE
	hitbox.collision_mask = Layers.PLAYER | Layers.WORLD
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = HITBOX_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	hitbox.add_child(collider)
	add_child(hitbox)
	hitbox.hit_landed.connect(_on_hit_landed)
	hitbox.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if not _initialized:
		_initialized = true
		_origin = global_position  # Position is assigned right after add_child
	_age += delta
	if _age >= lifetime:
		queue_free()
		return
	var offset: Vector2 = Vector2.ZERO
	if _wave_amplitude != 0.0:
		var perpendicular: Vector2 = Vector2(-_direction.y, _direction.x)
		offset = perpendicular * _wave_amplitude * sin(_wave_frequency * _age + _wave_phase)
	global_position = _origin + _direction * _speed * _age + offset


func _on_hit_landed(_hurtbox: HurtboxComponent, _applied: int) -> void:
	queue_free()


func _on_body_entered(_body: Node2D) -> void:
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, VISUAL_RADIUS, FILL_COLOR)
	draw_circle(Vector2.ZERO, VISUAL_RADIUS * 0.4, CORE_COLOR)
	draw_arc(Vector2.ZERO, VISUAL_RADIUS, 0.0, TAU, 16, OUTLINE_COLOR, 2.0, true)
