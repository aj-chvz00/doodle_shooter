class_name Explosion
extends Node2D
## Area explosion: a circular HitboxComponent active for a moment + doodle
## visual effect (smoke, fire, core and strokes). Use Explosion.spawn().
## Player explosions damage enemies; enemy ones damage the player.

const DURATION: float = 0.45
const ACTIVE_TIME: float = 0.1
const SHAKE_STRENGTH: float = 10.0
const SHAKE_TIME: float = 0.3
const ANIM_FPS: float = 8.0
const BOIL_JITTER_FACTOR: float = 0.06
const RAY_COUNT: int = 8

var radius: float = 120.0
var damage: int = 50
var from_player: bool = true
var damage_type: DamageTypes.Type = DamageTypes.Type.EXPLOSION
## true = subtle effect (no shake, quiet sound), e.g. decorative explosions.
var quiet: bool = false

var _age: float = 0.0
var _hitbox: HitboxComponent


## Spawns the explosion deferred (safe inside physics callbacks).
static func spawn(parent: Node, world_position: Vector2, blast_radius: float, blast_damage: int,
		player_owned: bool = true, type: DamageTypes.Type = DamageTypes.Type.EXPLOSION, is_quiet: bool = false) -> void:
	if parent == null:
		return
	var explosion: Explosion = Explosion.new()
	explosion.radius = blast_radius
	explosion.damage = blast_damage
	explosion.from_player = player_owned
	explosion.damage_type = type
	explosion.quiet = is_quiet
	var parent_2d: Node2D = parent as Node2D
	explosion.position = parent_2d.to_local(world_position) if parent_2d != null else world_position
	parent.add_child.call_deferred(explosion)


func _ready() -> void:
	_hitbox = HitboxComponent.new()
	_hitbox.damage = damage
	_hitbox.damage_type = damage_type
	_hitbox.source_kind = DamageSource.EXPLOSION
	_hitbox.collision_layer = 0
	_hitbox.collision_mask = Layers.ENEMY if from_player else Layers.PLAYER
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	_hitbox.add_child(collider)
	add_child(_hitbox)
	material = DoodleDraw.shared_boil_material()
	if quiet:
		AudioManager.play_sfx(&"explosion", -12.0, 1.4)
	else:
		AudioManager.play_sfx(&"explosion")
		Events.camera_shake_requested.emit(SHAKE_STRENGTH, SHAKE_TIME)


func _process(delta: float) -> void:
	_age += delta
	if _age >= ACTIVE_TIME and _hitbox != null and _hitbox.monitoring:
		_hitbox.set_active(false)
	if _age >= DURATION:
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var progress: float = clampf(_age / DURATION, 0.0, 1.0)
	var step: int = floori(_age * ANIM_FPS)
	var grow: float = 1.0 - pow(1.0 - minf(progress * 2.5, 1.0), 3.0)
	var r: float = radius * (0.35 + 0.65 * grow)
	var fade: float = 1.0 - smoothstep(0.55, 1.0, progress)
	var jitter: float = maxf(2.0, r * BOIL_JITTER_FACTOR)
	var ink: Color = Color(0.2, 0.2, 0.2, 0.7 * fade)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(r * 1.05, r * 0.95), Color(0.55, 0.55, 0.55, 0.45 * fade), ink, 3.0, jitter, 100 + step)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(r * 0.85, r * 0.8), Color(1.0, 0.55, 0.15, 0.9 * fade), Color(0.5, 0.15, 0.05, fade), 3.0, jitter, 200 + step)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(r * 0.5, r * 0.45), Color(1.0, 0.9, 0.3, fade), Color(0.8, 0.4, 0.1, 0.0), 2.0, jitter, 300 + step)
	for i: int in RAY_COUNT:
		var dir: Vector2 = Vector2.from_angle(TAU * float(i) / float(RAY_COUNT) + float(step) * 0.3)
		DoodleDraw.line(self, dir * r * 0.95, dir * r * 1.3, Color(0.15, 0.1, 0.1, fade), 2.5, 1.0, 400 + i + step)
