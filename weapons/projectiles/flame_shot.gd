class_name FlameShot
extends Node2D
## Bocanada del lanzallamas: crece y se desvanece, atraviesa enemigos, daño leve
## de tipo FUEGO + quemadura en el tiempo. Se detiene contra el mundo.

const START_RADIUS: float = 8.0
const END_RADIUS: float = 24.0
const HITBOX_RADIUS: float = 14.0
const ANIM_FPS: float = 12.0

var velocity: Vector2 = Vector2.ZERO
var lifetime: float = 0.45
var damage: int = 4
var burn_dps: float = 8.0
var burn_duration: float = 3.0
var from_player: bool = true

var _age: float = 0.0


func setup(weapon: WeaponData, direction: Vector2, final_damage: int, player_owned: bool = true) -> void:
	velocity = direction.normalized() * weapon.bullet_speed
	lifetime = weapon.bullet_lifetime
	damage = final_damage
	burn_dps = weapon.burn_dps
	burn_duration = weapon.burn_duration
	from_player = player_owned


func _ready() -> void:
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = damage
	hitbox.damage_type = DamageTypes.Type.FIRE
	hitbox.burn_dps = burn_dps
	hitbox.burn_duration = burn_duration
	hitbox.collision_layer = Layers.PLAYER_PROJECTILE if from_player else Layers.ENEMY_PROJECTILE
	hitbox.collision_mask = (Layers.ENEMY if from_player else Layers.PLAYER) | Layers.WORLD
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = HITBOX_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	hitbox.add_child(collider)
	add_child(hitbox)
	hitbox.body_entered.connect(_on_body_entered)
	material = DoodleDraw.shared_boil_material()


func _physics_process(delta: float) -> void:
	_age += delta
	position += velocity * delta
	if _age >= lifetime:
		queue_free()
		return
	queue_redraw()


func _on_body_entered(_body: Node2D) -> void:
	queue_free()


func _draw() -> void:
	var progress: float = clampf(_age / lifetime, 0.0, 1.0)
	var r: float = lerpf(START_RADIUS, END_RADIUS, progress)
	var alpha: float = 1.0 - progress
	var step: int = floori(_age * ANIM_FPS)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(r, r * 0.8), Color(1.0, 0.5, 0.1, 0.85 * alpha),
			Color(0.6, 0.2, 0.05, 0.8 * alpha), 2.0, 2.0, 10 + step)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(r * 0.55, r * 0.45), Color(1.0, 0.9, 0.3, 0.9 * alpha),
			Color(1.0, 0.9, 0.3, 0.0), 1.0, 1.5, 20 + step)
