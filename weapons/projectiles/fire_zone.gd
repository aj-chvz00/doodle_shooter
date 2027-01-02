class_name FireZone
extends Node2D
## Fire zone on the ground (molotov): repeated damage + burn while it lasts.
## Origin = center of the base. Use FireZone.spawn().

const HEIGHT: float = 44.0
const FLAME_SPACING: float = 22.0
const FLAME_WIDTH: float = 20.0
const FLAME_MIN_HEIGHT: float = 22.0
const FADE_TIME: float = 0.8
const ANIM_FPS: float = 8.0
const TICK_INTERVAL: float = 0.3

var half_width: float = 80.0
var duration: float = 4.0
var tick_damage: int = 3
var burn_dps: float = 10.0
var burn_duration: float = 3.0
var from_player: bool = true

var _time_left: float = 0.0
var _last_step: int = -1


static func spawn(parent: Node, world_position: Vector2, zone_half_width: float, zone_duration: float,
		damage_per_tick: int, dps: float, burn_time: float, player_owned: bool = true) -> void:
	if parent == null:
		return
	var zone: FireZone = FireZone.new()
	zone.half_width = zone_half_width
	zone.duration = zone_duration
	zone.tick_damage = damage_per_tick
	zone.burn_dps = dps
	zone.burn_duration = burn_time
	zone.from_player = player_owned
	var parent_2d: Node2D = parent as Node2D
	zone.position = parent_2d.to_local(world_position) if parent_2d != null else world_position
	parent.add_child.call_deferred(zone)


func _ready() -> void:
	_time_left = duration
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = tick_damage
	hitbox.damage_type = DamageTypes.Type.FIRE
	hitbox.source_kind = DamageSource.FIRE
	hitbox.tick_interval = TICK_INTERVAL
	hitbox.burn_dps = burn_dps
	hitbox.burn_duration = burn_duration
	hitbox.collision_layer = 0
	hitbox.collision_mask = Layers.ENEMY if from_player else Layers.PLAYER
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = Vector2(half_width * 2.0, HEIGHT)
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = box
	collider.position = Vector2(0.0, -HEIGHT * 0.5)
	hitbox.add_child(collider)
	add_child(hitbox)
	material = DoodleDraw.shared_boil_material()


func _process(delta: float) -> void:
	_time_left -= delta
	if _time_left <= 0.0:
		queue_free()
		return
	modulate.a = clampf(_time_left / FADE_TIME, 0.0, 1.0)
	var step: int = floori(float(Time.get_ticks_msec()) / 1000.0 * ANIM_FPS)
	if step != _last_step:
		_last_step = step
		queue_redraw()


func _draw() -> void:
	var count: int = maxi(1, int(half_width * 2.0 / FLAME_SPACING))
	var spacing: float = half_width * 2.0 / float(count)
	for i: int in count:
		var x: float = -half_width + spacing * (float(i) + 0.5)
		var flame_height: float = FLAME_MIN_HEIGHT + float((i * 37 + _last_step * 11) % 17)
		DoodleShapes.draw_flame(self, Vector2(x, 0.0), flame_height, FLAME_WIDTH, i * 13 + _last_step * 7)
