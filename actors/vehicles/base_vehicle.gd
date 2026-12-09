class_name BaseVehicle
extends CharacterBody2D
## Rideable vehicle. The player enters/exits with "interact". While piloting, the
## player is hidden and collisionless, and the vehicle uses its weapon with the mouse
## (or joystick) and "shoot". When destroyed it explodes and ejects the player.
## Subclasses (Jeep, PaperPlane) implement _drive(), _idle() and _draw().

const MOUNT_MARGIN: float = 40.0
const HURTBOX_SCALE: float = 0.9
const MUZZLE_REACH: float = 46.0
const KICK_RECOVERY: float = 60.0
const EJECT_VELOCITY: Vector2 = Vector2(0.0, -420.0)
const EJECT_IFRAMES: float = 1.2
const DISMOUNT_VELOCITY: Vector2 = Vector2(0.0, -300.0)
const SMOKE_THRESHOLD: float = 0.4
const PROMPT_FONT_SIZE: int = 16
const PROMPT_COLOR: Color = Color(0.1, 0.12, 0.3)
const PROMPT_Y_MARGIN: float = 18.0

var data: VehicleData
var pilot: Player
var facing: int = 1
var aim_direction: Vector2 = Vector2.RIGHT

var health: HealthComponent
var hurtbox: HurtboxComponent
var flash: FlashOnHitComponent

var _nearby: Player
var _cooldown: float = 0.0
var _kick: float = 0.0
var _anim_time: float = 0.0
var _center: Vector2 = Vector2.ZERO


func setup(vehicle_data: VehicleData) -> void:
	data = vehicle_data


func _ready() -> void:
	if data == null:
		push_error("BaseVehicle has no VehicleData")
		queue_free()
		return
	add_to_group("vehicles")
	collision_layer = Layers.VEHICLE
	collision_mask = Layers.WORLD
	_center = Vector2(0.0, -data.size.y * 0.5) if data.kind == VehicleData.Kind.GROUND else Vector2.ZERO

	var body_shape: RectangleShape2D = RectangleShape2D.new()
	body_shape.size = data.size
	var body_collider: CollisionShape2D = CollisionShape2D.new()
	body_collider.shape = body_shape
	body_collider.position = _center
	add_child(body_collider)

	health = HealthComponent.new()
	health.setup(data.max_health)
	add_child(health)
	health.died.connect(_on_died)
	health.health_changed.connect(_on_health_changed)

	# Enemy projectiles look for the "player" layer: the occupied vehicle uses it
	hurtbox = HurtboxComponent.new()
	hurtbox.health = health
	hurtbox.collision_layer = Layers.PLAYER
	hurtbox.collision_mask = 0
	var hurt_shape: RectangleShape2D = RectangleShape2D.new()
	hurt_shape.size = data.size * HURTBOX_SCALE
	var hurt_collider: CollisionShape2D = CollisionShape2D.new()
	hurt_collider.shape = hurt_shape
	hurt_collider.position = _center
	hurtbox.add_child(hurt_collider)
	add_child(hurtbox)
	hurtbox.set_enabled(false)  # Parked = invulnerable
	hurtbox.hurt.connect(_on_hurt)

	flash = FlashOnHitComponent.new()
	flash.target = self
	add_child(flash)

	var mount_area: Area2D = Area2D.new()
	mount_area.collision_layer = 0
	mount_area.collision_mask = Layers.PLAYER
	var mount_shape: RectangleShape2D = RectangleShape2D.new()
	mount_shape.size = data.size + Vector2(MOUNT_MARGIN * 2.0, MOUNT_MARGIN)
	var mount_collider: CollisionShape2D = CollisionShape2D.new()
	mount_collider.shape = mount_shape
	mount_collider.position = _center
	mount_area.add_child(mount_collider)
	add_child(mount_area)
	mount_area.body_entered.connect(_on_mount_body_entered)
	mount_area.body_exited.connect(_on_mount_body_exited)

	material = DoodleDraw.shared_boil_material()
	_build_extra()


# ------------------------------------------------------------ Virtual methods
func _build_extra() -> void:
	pass


## Movement with a pilot (calls move_and_slide).
func _drive(_delta: float) -> void:
	move_and_slide()


## Movement without a pilot (calls move_and_slide).
func _idle(_delta: float) -> void:
	move_and_slide()


## Point from which the weapon aims/fires.
func turret_global() -> Vector2:
	return global_position + _center


func fire_direction() -> Vector2:
	return aim_direction


## Where the player appears when exiting (relative to the vehicle).
func dismount_point() -> Vector2:
	return Vector2(0.0, -data.size.y - 6.0)


# ------------------------------------------------------------ Pilot
## Player position while piloting: the arm (shoulder) sits over the turret,
## so mouse aiming is computed from the vehicle's weapon.
func seat_global() -> Vector2:
	return turret_global() - Player.SHOULDER_STAND


func mount(player: Player) -> void:
	pilot = player
	hurtbox.set_enabled(true)
	player.enter_vehicle(self)
	AudioManager.play_sfx(&"pickup")
	Events.vehicle_health_changed.emit(health.current_health, health.max_health)


func dismount() -> void:
	var rider: Player = pilot
	if rider == null:
		return
	pilot = null
	hurtbox.set_enabled(false)
	rider.global_position = global_position + dismount_point()
	rider.exit_vehicle(DISMOUNT_VELOCITY + Vector2(float(facing) * 120.0, 0.0))


func _on_mount_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player != null:
		_nearby = player


func _on_mount_body_exited(body: Node2D) -> void:
	if body == _nearby:
		_nearby = null


# ------------------------------------------------------------ Loop
func _physics_process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	_kick = maxf(0.0, _kick - KICK_RECOVERY * delta)
	_anim_time += delta
	if Input.is_action_just_pressed("interact"):
		if pilot != null:
			dismount()
		elif _nearby != null and not _nearby.is_dead and _nearby.in_vehicle == null:
			mount(_nearby)
	if pilot != null:
		aim_direction = pilot.aim_direction
		_drive(delta)
		if pilot != null and pilot.wants_to_fire():
			_try_fire()
	else:
		_idle(delta)
	queue_redraw()


func _try_fire() -> void:
	var weapon: WeaponData = data.weapon
	if weapon == null or _cooldown > 0.0:
		return
	var parent: Node = get_parent()
	if parent == null:
		return
	_cooldown = weapon.shot_interval() / maxf(pilot.weapons.fire_rate_multiplier, 0.1)
	var direction: Vector2 = fire_direction()
	var damage: int = maxi(1, roundi(float(weapon.damage) * pilot.weapons.damage_multiplier))
	for i: int in maxi(weapon.pellets, 1):
		var angle: float = direction.angle() + deg_to_rad(weapon.spread_degrees) * randf_range(-0.5, 0.5)
		var bullet: Bullet = Bullet.new()
		bullet.setup(weapon, Vector2.from_angle(angle), damage, true)
		parent.add_child(bullet)
		bullet.global_position = turret_global() + direction * MUZZLE_REACH
	_kick = minf(weapon.recoil * 0.12, 8.0)
	AudioManager.play_sfx(weapon.sfx_id, -2.0, 1.0, 0.05)


# ------------------------------------------------------------ Damage
func _on_hurt(_applied: int, _hitbox: HitboxComponent) -> void:
	flash.flash()
	AudioManager.play_sfx(&"hit", -6.0, 0.8)


func _on_health_changed(current: int, maximum: int) -> void:
	if pilot != null:
		Events.vehicle_health_changed.emit(current, maximum)


func _on_died() -> void:
	var rider: Player = pilot
	if rider != null:
		pilot = null
		rider.global_position = global_position + dismount_point()
		rider.exit_vehicle(EJECT_VELOCITY)
		rider.iframe_timer = EJECT_IFRAMES
		rider.flash.start_blink(EJECT_IFRAMES)
	Explosion.spawn(get_parent(), global_position + _center, data.explosion_radius, data.explosion_damage, true)
	queue_free()


# ------------------------------------------------------------ Drawing
func _draw_prompt() -> void:
	if pilot == null and _nearby != null:
		draw_string(ThemeDB.fallback_font, Vector2(-80.0, -data.size.y - PROMPT_Y_MARGIN - (data.size.y * 0.5 if data.kind == VehicleData.Kind.AIR else 0.0)),
				"[E] Subir: " + data.display_name, HORIZONTAL_ALIGNMENT_CENTER, 160.0, PROMPT_FONT_SIZE, PROMPT_COLOR)


func _draw_smoke() -> void:
	if health == null or health.get_ratio() >= SMOKE_THRESHOLD:
		return
	for i: int in 3:
		var t: float = fmod(_anim_time * 1.5 + float(i) * 0.33, 1.0)
		var pos: Vector2 = _center + Vector2(float(facing) * 24.0 + sin(t * 6.0 + float(i)) * 5.0, -data.size.y * 0.5 - 6.0 - t * 40.0)
		draw_circle(pos, 5.0 + t * 8.0, Color(0.35, 0.35, 0.35, 0.55 * (1.0 - t)))
