class_name Player
extends CharacterBody2D
## Player: movement with coyote time and jump buffer, variable jump, double jump
## (powerup), crouch, dash with i-frames, 360 aiming (mouse / stick / touch),
## small hitbox, i-frames and knockback. Built in code (no .tscn).
## The states (ground/air/dash/dead) live in player_states.gd.

enum AimSource { MOUSE, STICK }

# --- Movement ---
const RUN_SPEED: float = 330.0
const RUN_ACCEL: float = 2800.0
const RUN_FRICTION: float = 2600.0
const AIR_CONTROL: float = 0.65
const GRAVITY: float = 1800.0
const FALL_GRAVITY_SCALE: float = 1.25
const MAX_FALL_SPEED: float = 1100.0
const JUMP_VELOCITY: float = -720.0
const JUMP_CUT_FACTOR: float = 0.45
const COYOTE_TIME: float = 0.1
const JUMP_BUFFER_TIME: float = 0.12
const CROUCH_SPEED_FACTOR: float = 0.4
# --- Dash ---
const DASH_SPEED: float = 780.0
const DASH_DURATION: float = 0.18
const DASH_COOLDOWN: float = 0.6
const DASH_IFRAMES: float = 0.28
const DASH_EXIT_SPEED_FACTOR: float = 0.4
const DASH_INPUT_DEADZONE: float = 0.2
# --- Damage ---
const MAX_HEALTH: int = Balance.PLAYER_MAX_HEALTH
const MAX_SHIELD: int = Balance.PLAYER_MAX_SHIELD
const MAX_ENERGY: int = Balance.PLAYER_MAX_ENERGY
const DASH_ENERGY_COST: int = Balance.DASH_ENERGY_COST
const HIT_IFRAMES: float = 1.2
const REVIVE_IFRAMES: float = 1.5
const HIT_STUN: float = 0.18
const SHIELD_IFRAMES: float = 0.4
const SHIELD_FLASH_COLOR: Color = Color(0.4, 0.8, 1.0)
const KNOCKBACK_X: float = 280.0
const KNOCKBACK_Y: float = -260.0
const SHAKE_ON_HIT: float = 6.0
const SHAKE_TIME: float = 0.2
# --- Body ---
const STAND_SIZE: Vector2 = Vector2(24.0, 54.0)
const CROUCH_SIZE: Vector2 = Vector2(24.0, 32.0)
const HURTBOX_RADIUS: float = 9.0
const HURTBOX_STAND_Y: float = -28.0
const HURTBOX_CROUCH_Y: float = -17.0
const SHOULDER_STAND: Vector2 = Vector2(0.0, -30.0)
const SHOULDER_CROUCH: Vector2 = Vector2(0.0, -18.0)
# --- Aiming ---
const TOUCH_AIM_DEADZONE: float = 0.25
const STICK_AIM_DEADZONE: float = 0.3
const MOUSE_MOVE_THRESHOLD: float = 1.0
const MIN_AIM_DISTANCE: float = 4.0
const DEATH_BOUNCE: Vector2 = Vector2(0.0, -420.0)

var facing: int = 1
var aim_direction: Vector2 = Vector2.RIGHT
var crouching: bool = false
var is_dead: bool = false

# Modifiable by powerups/weapons
var double_jump_enabled: bool = false
var invincible: bool = false
var external_speed_multiplier: float = 1.0
var jump_multiplier: float = 1.0
## Written by the WeaponHandler (minigun/M249 slow the player while firing).
var weapon_speed_multiplier: float = 1.0

# Timers
var coyote_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var dash_iframe_timer: float = 0.0
var iframe_timer: float = 0.0
var stun_timer: float = 0.0
var jumps_used: int = 0
var air_dash_available: bool = true

# Components and nodes
var health: HealthComponent
var shield: ShieldComponent
var energy: EnergyComponent
var velocity_component: VelocityComponent
var hurtbox: HurtboxComponent
var flash: FlashOnHitComponent
var machine: StateMachine
var rig: Node2D
var visual: PlayerVisual
var arm: AimArm
var heart: HitHeart
var weapons: WeaponHandler
var powerups: PowerupManager
var shield_visual: ShieldVisual
## Vehicle being piloted (null = on foot).
var in_vehicle: BaseVehicle

var _body_shape: CollisionShape2D
var _hurtbox_shape: CollisionShape2D
var _touch_aim: Vector2 = Vector2.ZERO
var _touch_firing: bool = false
var _aim_source: AimSource = AimSource.MOUSE
var _last_mouse: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("player")
	collision_layer = Layers.PLAYER
	collision_mask = Layers.WORLD
	_build()
	apply_skin(_resolve_skin())
	weapons.equip_loadout()
	machine.setup(self)
	Events.touch_aim_changed.connect(_on_touch_aim_changed)
	Events.player_health_changed.emit(health.current_health, health.max_health)
	Events.player_shield_changed.emit(shield.current_shield, shield.max_shield)
	Events.player_energy_changed.emit(energy.current_energy, energy.max_energy)


func _build() -> void:
	# World collision
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = STAND_SIZE
	_body_shape = CollisionShape2D.new()
	_body_shape.shape = shape
	_body_shape.position = Vector2(0.0, -STAND_SIZE.y * 0.5)
	add_child(_body_shape)

	# Components
	health = HealthComponent.new()
	health.setup(MAX_HEALTH)
	add_child(health)
	health.damaged.connect(_on_damaged)
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)

	shield = ShieldComponent.new()
	shield.setup(MAX_SHIELD)
	add_child(shield)
	shield.shield_changed.connect(_on_shield_changed)
	shield.absorbed.connect(_on_shield_absorbed)

	energy = EnergyComponent.new()
	energy.setup(MAX_ENERGY)
	add_child(energy)
	energy.energy_changed.connect(_on_energy_changed)

	velocity_component = VelocityComponent.new()
	velocity_component.max_speed = RUN_SPEED
	velocity_component.acceleration = RUN_ACCEL
	velocity_component.friction = RUN_FRICTION
	velocity_component.air_control = AIR_CONTROL
	velocity_component.gravity = GRAVITY
	velocity_component.max_fall_speed = MAX_FALL_SPEED
	add_child(velocity_component)

	# Small hurtbox (the player's real hitbox)
	hurtbox = HurtboxComponent.new()
	hurtbox.health = health
	hurtbox.collision_layer = Layers.PLAYER
	hurtbox.collision_mask = 0
	var hurt_shape: CircleShape2D = CircleShape2D.new()
	hurt_shape.radius = HURTBOX_RADIUS
	_hurtbox_shape = CollisionShape2D.new()
	_hurtbox_shape.shape = hurt_shape
	_hurtbox_shape.position = Vector2(0.0, HURTBOX_STAND_Y)
	hurtbox.add_child(_hurtbox_shape)
	add_child(hurtbox)
	hurtbox.hurt.connect(_on_hurt)
	hurtbox.shield = shield

	# Drawing (the "boil" material goes on the rig; children inherit it)
	rig = Node2D.new()
	rig.material = DoodleDraw.make_boil_material()
	add_child(rig)
	visual = PlayerVisual.new()
	visual.use_parent_material = true
	rig.add_child(visual)
	arm = AimArm.new()
	arm.use_parent_material = true
	arm.position = SHOULDER_STAND
	rig.add_child(arm)
	heart = HitHeart.new()
	heart.use_parent_material = true
	heart.position = Vector2(0.0, HURTBOX_STAND_Y)
	heart.visible = false
	rig.add_child(heart)

	flash = FlashOnHitComponent.new()
	flash.target = rig
	add_child(flash)

	shield_visual = ShieldVisual.new()
	shield_visual.player = self
	shield_visual.use_parent_material = true
	shield_visual.position = Vector2(0.0, HURTBOX_STAND_Y)
	rig.add_child(shield_visual)

	weapons = WeaponHandler.new()
	weapons.player = self
	add_child(weapons)

	powerups = PowerupManager.new()
	powerups.player = self
	add_child(powerups)

	# State machine
	machine = StateMachine.new()
	add_child(machine)
	machine.add_state(&"ground", PlayerStates.GroundState.new())
	machine.add_state(&"air", PlayerStates.AirState.new())
	machine.add_state(&"dash", PlayerStates.DashState.new())
	machine.add_state(&"dead", PlayerStates.DeadState.new())
	machine.add_state(&"vehicle", PlayerStates.VehicleState.new())
	machine.initial_state = &"ground"


func _resolve_skin() -> SkinData:
	var skin: SkinData = GameManager.get_skin(SaveSystem.get_selected_skin())
	return skin if skin != null else SkinData.new()


func apply_skin(skin: SkinData) -> void:
	visual.apply_skin(skin)
	arm.apply_skin(skin)


func _physics_process(delta: float) -> void:
	_update_timers(delta)
	if not is_dead:
		_update_aim()
	heart.visible = not is_dead and bool(SaveSystem.get_setting("show_hitbox", true)) \
			and (iframe_timer > 0.0 or dash_iframe_timer > 0.0)


func _update_timers(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		jumps_used = 0
		air_dash_available = true
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)
		# If you fall off a ledge without jumping, the next jump counts as a double jump
		if coyote_timer <= 0.0 and jumps_used == 0:
			jumps_used = 1
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	dash_iframe_timer = maxf(0.0, dash_iframe_timer - delta)
	iframe_timer = maxf(0.0, iframe_timer - delta)
	stun_timer = maxf(0.0, stun_timer - delta)
	health.invulnerable = invincible or iframe_timer > 0.0 or dash_iframe_timer > 0.0


# ------------------------------------------------------------------ Aiming
func _update_aim() -> void:
	var new_direction: Vector2 = aim_direction
	if GameManager.touch_controls_enabled():
		if _touch_aim.length() > TOUCH_AIM_DEADZONE:
			new_direction = _touch_aim.normalized()
	else:
		var stick: Vector2 = Vector2(Input.get_axis("aim_left", "aim_right"), Input.get_axis("aim_up", "aim_down"))
		var mouse: Vector2 = get_viewport().get_mouse_position()
		if mouse.distance_to(_last_mouse) > MOUSE_MOVE_THRESHOLD:
			_aim_source = AimSource.MOUSE
			_last_mouse = mouse
		if stick.length() > STICK_AIM_DEADZONE:
			_aim_source = AimSource.STICK
			new_direction = stick.normalized()
		elif _aim_source == AimSource.MOUSE:
			var to_mouse: Vector2 = get_global_mouse_position() - arm.global_position
			if to_mouse.length() > MIN_AIM_DISTANCE:
				new_direction = to_mouse.normalized()
	aim_direction = new_direction
	arm.aim_at(aim_direction.angle())
	facing = 1 if aim_direction.x >= 0.0 else -1
	visual.scale.x = float(facing)


func _on_touch_aim_changed(direction: Vector2, is_firing: bool) -> void:
	_touch_aim = direction
	_touch_firing = is_firing


## Does the player want to shoot? (queried by the WeaponHandler).
## With touch controls the "shoot" action is ignored because touch emulates the mouse.
func wants_to_fire() -> bool:
	if is_dead:
		return false
	if GameManager.touch_controls_enabled():
		return _touch_firing
	return Input.is_action_pressed("shoot")


# ------------------------------------------------------------------- Actions
func horizontal_input() -> float:
	if stun_timer > 0.0:
		return 0.0
	return Input.get_axis("move_left", "move_right")


## Horizontal movement (inactive during stun so knockback is respected).
func apply_run(delta: float) -> void:
	if stun_timer > 0.0:
		return
	var crouch_factor: float = CROUCH_SPEED_FACTOR if crouching else 1.0
	velocity_component.speed_multiplier = external_speed_multiplier * weapon_speed_multiplier * crouch_factor
	velocity_component.move_horizontal(self, horizontal_input(), delta)


## Jumps if a jump is buffered and (coyote time or double jump is available).
func try_jump() -> bool:
	if jump_buffer_timer <= 0.0 or stun_timer > 0.0:
		return false
	if coyote_timer > 0.0:
		_do_jump()
		jumps_used = 1
		return true
	if double_jump_enabled and jumps_used < 2:
		_do_jump()
		jumps_used = 2
		return true
	return false


func _do_jump() -> void:
	velocity.y = JUMP_VELOCITY * jump_multiplier
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	AudioManager.play_sfx(&"jump", -6.0, 1.0, 0.05)


## Starts a dash if the button was pressed and it is available. Returns true if the state changed.
func try_dash() -> bool:
	if not Input.is_action_just_pressed("dash"):
		return false
	if dash_cooldown_timer > 0.0 or stun_timer > 0.0:
		return false
	if not is_on_floor() and not air_dash_available:
		return false
	if not energy.try_spend(DASH_ENERGY_COST):
		return false
	var axis: float = Input.get_axis("move_left", "move_right")
	var direction: float = signf(axis) if absf(axis) > DASH_INPUT_DEADZONE else float(facing)
	machine.transition_to(&"dash", {"direction": direction})
	return true


func can_stand() -> bool:
	return not test_move(global_transform, Vector2(0.0, -(STAND_SIZE.y - CROUCH_SIZE.y)))


func set_crouching(value: bool) -> void:
	if value == crouching:
		return
	if not value and not can_stand():
		return  # Low ceiling: stays crouched
	crouching = value
	var size: Vector2 = CROUCH_SIZE if crouching else STAND_SIZE
	(_body_shape.shape as RectangleShape2D).size = size
	_body_shape.position = Vector2(0.0, -size.y * 0.5)
	_hurtbox_shape.position = Vector2(0.0, HURTBOX_CROUCH_Y if crouching else HURTBOX_STAND_Y)
	heart.position = _hurtbox_shape.position
	arm.position = SHOULDER_CROUCH if crouching else SHOULDER_STAND


func update_visual() -> void:
	visual.set_pose(absf(velocity.x) > PlayerVisual.MOVING_SPEED_THRESHOLD and is_on_floor(),
			crouching, not is_on_floor(), velocity.y, machine.is_in(&"dash"))


# --------------------------------------------------------------------- Damage
func _on_hurt(_applied: int, hitbox: HitboxComponent) -> void:
	var dir: float = signf(global_position.x - hitbox.global_position.x)
	if dir == 0.0:
		dir = float(-facing)
	velocity = Vector2(dir * KNOCKBACK_X, KNOCKBACK_Y)
	stun_timer = HIT_STUN


func _on_damaged(amount: int) -> void:
	iframe_timer = HIT_IFRAMES
	flash.flash()
	flash.start_blink(HIT_IFRAMES)
	AudioManager.play_sfx(&"hurt")
	Events.player_damaged.emit(amount)
	Events.camera_shake_requested.emit(SHAKE_ON_HIT, SHAKE_TIME)


func _on_health_changed(current: int, maximum: int) -> void:
	Events.player_health_changed.emit(current, maximum)


func _on_shield_changed(current: int, maximum: int) -> void:
	Events.player_shield_changed.emit(current, maximum)


func _on_energy_changed(current: int, maximum: int) -> void:
	Events.player_energy_changed.emit(current, maximum)


func _on_died() -> void:
	is_dead = true
	machine.transition_to(&"dead")
	AudioManager.play_sfx(&"death")
	Events.player_died.emit()


func _on_shield_absorbed(_amount: int) -> void:
	iframe_timer = maxf(iframe_timer, SHIELD_IFRAMES)
	flash.flash(SHIELD_FLASH_COLOR)
	AudioManager.play_sfx(&"hit", -4.0, 1.5)


## Puts the player in a vehicle (called by the vehicle itself).
func enter_vehicle(vehicle: BaseVehicle) -> void:
	if in_vehicle != null or is_dead:
		return
	in_vehicle = vehicle
	machine.transition_to(&"vehicle")


## Exits the vehicle with an ejection velocity.
func exit_vehicle(eject_velocity: Vector2 = Vector2.ZERO) -> void:
	if in_vehicle == null:
		return
	in_vehicle = null
	velocity = eject_velocity
	machine.transition_to(&"air")


## Enables/disables body, hurtbox and drawing (while piloting a vehicle).
func set_body_active(active: bool) -> void:
	_body_shape.set_deferred("disabled", not active)
	hurtbox.set_enabled(active)
	rig.visible = active


## Respawns at `at_position` with full health and i-frames.
func revive(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	is_dead = false
	health.setup(MAX_HEALTH)
	shield.setup(MAX_SHIELD)
	energy.setup(MAX_ENERGY)
	rig.rotation = 0.0
	rig.modulate = Color.WHITE
	arm.visible = true
	iframe_timer = REVIVE_IFRAMES
	flash.start_blink(REVIVE_IFRAMES)
	machine.transition_to(&"ground")
