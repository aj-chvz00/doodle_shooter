class_name Jeep
extends BaseVehicle
## Jeep garabateado con torreta apuntable (ratón / joystick) que dispara con "shoot".
## Conduce con A/D, salta con el botón de salto y embiste enemigos a gran velocidad.

const GRAVITY: float = 1800.0
const MAX_FALL_SPEED: float = 1100.0
const WHEEL_RADIUS: float = 14.0
const WHEEL_X: float = 46.0
const TURRET_X: float = -8.0
const TURRET_Y: float = -58.0
const STEER_DEADZONE: float = 0.1
const RAM_SPEED: float = 220.0
const RAM_DAMAGE: int = 25
const RAM_TICK: float = 0.4
const OUTLINE: Color = Color(0.1, 0.12, 0.2)

var _wheel_angle: float = 0.0
var _ram_hitbox: HitboxComponent
var _ram_active: bool = false


func _build_extra() -> void:
	_ram_hitbox = HitboxComponent.new()
	_ram_hitbox.damage = RAM_DAMAGE
	_ram_hitbox.tick_interval = RAM_TICK
	_ram_hitbox.collision_layer = 0
	_ram_hitbox.collision_mask = Layers.ENEMY
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = data.size
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = box
	collider.position = _center
	_ram_hitbox.add_child(collider)
	add_child(_ram_hitbox)
	_ram_hitbox.set_active(false)


func turret_global() -> Vector2:
	return global_position + Vector2(float(facing) * TURRET_X, TURRET_Y)


func _drive(delta: float) -> void:
	var axis: float = Input.get_axis("move_left", "move_right")
	if absf(axis) > STEER_DEADZONE:
		facing = 1 if axis > 0.0 else -1
		velocity.x = move_toward(velocity.x, axis * data.max_speed, data.acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, data.friction * delta)
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = data.jump_velocity
	_step(delta)


func _idle(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, data.friction * delta)
	_step(delta)


func _step(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)
	move_and_slide()
	_wheel_angle += velocity.x * delta / WHEEL_RADIUS
	var ramming: bool = pilot != null and absf(velocity.x) > RAM_SPEED
	if ramming != _ram_active:
		_ram_active = ramming
		_ram_hitbox.set_active(ramming)


func _draw() -> void:
	if data == null:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))
	var body: Color = data.body_color
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(-72.0, -36.0, 144.0, 22.0)), body, OUTLINE, 3.0, 1.2, 701)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(-30, -36), Vector2(-22, -54), Vector2(26, -54), Vector2(38, -36)]),
			body.lightened(0.1), OUTLINE, 3.0, 1.0, 702)
	DoodleDraw.shape(self, PackedVector2Array([Vector2(8, -37), Vector2(14, -52), Vector2(26, -52), Vector2(34, -37)]),
			Color(0.7, 0.85, 0.95), OUTLINE, 2.0, 0.6, 703)
	DoodleDraw.hatch_rect(self, Rect2(-66.0, -30.0, 60.0, 12.0), Color(OUTLINE, 0.35), 5.0, 1.0, 0.3, 704)
	draw_circle(Vector2(70.0, -28.0), 4.0, Color(1.0, 0.9, 0.3))
	for wheel_x: float in [-WHEEL_X, WHEEL_X]:
		_draw_wheel(Vector2(wheel_x, -WHEEL_RADIUS))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	_draw_turret()
	_draw_smoke()
	_draw_prompt()


func _draw_wheel(center: Vector2) -> void:
	DoodleDraw.ellipse(self, center, Vector2(WHEEL_RADIUS, WHEEL_RADIUS), Color(0.25, 0.25, 0.3), OUTLINE, 3.0, 0.8, 705)
	for i: int in 3:
		var a: float = _wheel_angle + PI * float(i) / 3.0
		var dir: Vector2 = Vector2.from_angle(a) * (WHEEL_RADIUS - 3.0)
		draw_line(center - dir, center + dir, Color(0.75, 0.75, 0.8), 2.0, true)


func _draw_turret() -> void:
	var pivot: Vector2 = Vector2(float(facing) * TURRET_X, TURRET_Y)
	DoodleDraw.ellipse(self, pivot, Vector2(9.0, 7.0), Color(0.3, 0.32, 0.36), OUTLINE, 2.4, 0.5, 706)
	var angle: float = aim_direction.angle()
	if data.weapon != null:
		DoodleShapes.draw_weapon(self, data.weapon.sprite_kind, data.weapon.sprite_size,
				pivot + aim_direction * (6.0 - _kick), 7, angle, cos(angle) < 0.0)
