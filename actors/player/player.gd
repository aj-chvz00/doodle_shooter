class_name Player
extends CharacterBody2D
## Player: movement with coyote time and jump buffer, variable jump, propulsion
## (an energy-costing double jump), crouch, a dash with 5 stages, 360 aiming
## (mouse / stick / touch), a body-sized hurtbox, i-frames and knockback.
## Built in code (no .tscn). All tuning numbers live in `Balance`; upgrade levels
## live in `PlayerStats`. The states (ground/air/dash/dead) live in player_states.gd.

enum AimSource { MOUSE, STICK }

const SHIELD_FLASH_COLOR: Color = Color(0.4, 0.8, 1.0)
const SHAKE_ON_HIT: float = 6.0
const SHAKE_TIME: float = 0.2
const NO_DODGE_KINDS: Array[StringName] = []
const DASH_HITBOX_SCALE: Vector2 = Vector2(1.3, 1.0)
# --- Body ---
const STAND_SIZE: Vector2 = Vector2(24.0, 54.0)
const CROUCH_SIZE: Vector2 = Vector2(24.0, 32.0)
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

## Upgrade levels and derived values. Assign before adding the node to use saved levels.
var stats: PlayerStats

# Modifiable by powerups/weapons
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
var _dash_hitbox: HitboxComponent
var _dash_shape: CollisionShape2D
var _touch_aim: Vector2 = Vector2.ZERO
var _touch_firing: bool = false
var _aim_source: AimSource = AimSource.MOUSE
var _last_mouse: Vector2 = Vector2.ZERO


func _ready() -> void:
	add_to_group("player")
	collision_layer = Layers.PLAYER
	collision_mask = Layers.WORLD
	if stats == null:
		stats = PlayerStats.new()
	_build()
	stats.changed.connect(_apply_stats)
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
	health.setup(stats.max_health())
	add_child(health)
	health.damaged.connect(_on_damaged)
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)

	shield = ShieldComponent.new()
	shield.setup(Balance.PLAYER_MAX_SHIELD, 0, Balance.SHIELD_OVERCHARGE_EXTRA)
	add_child(shield)
	shield.shield_changed.connect(_on_shield_changed)
	shield.absorbed.connect(_on_shield_absorbed)

	energy = EnergyComponent.new()
	energy.setup(stats.max_energy())
	add_child(energy)
	energy.energy_changed.connect(_on_energy_changed)
	_apply_energy_regen()

	velocity_component = VelocityComponent.new()
	velocity_component.max_speed = Balance.RUN_SPEED
	velocity_component.acceleration = Balance.RUN_ACCEL
	velocity_component.friction = Balance.RUN_FRICTION
	velocity_component.air_control = Balance.AIR_CONTROL
	velocity_component.gravity = Balance.GRAVITY
	velocity_component.max_fall_speed = Balance.MAX_FALL_SPEED
	add_child(velocity_component)

	# Hurtbox (the player's real hitbox): the size of the body, scaled by Balance.PLAYER_HURTBOX_SCALE
	hurtbox = HurtboxComponent.new()
	hurtbox.health = health
	hurtbox.collision_layer = Layers.PLAYER
	hurtbox.collision_mask = 0
	var hurt_shape: RectangleShape2D = RectangleShape2D.new()
	_hurtbox_shape = CollisionShape2D.new()
	_hurtbox_shape.shape = hurt_shape
	hurtbox.add_child(_hurtbox_shape)
	add_child(hurtbox)
	hurtbox.hurt.connect(_on_hurt)
	hurtbox.hit_received.connect(_on_hit_received)
	hurtbox.dodged.connect(_on_dodged)
	hurtbox.shield = shield

	# Dash hitbox: only active during the damage dash (stage 4+)
	_dash_hitbox = HitboxComponent.new()
	_dash_hitbox.damage = Balance.DASH_DAMAGE
	_dash_hitbox.collision_layer = 0
	_dash_hitbox.collision_mask = Layers.ENEMY
	var dash_rect: RectangleShape2D = RectangleShape2D.new()
	_dash_shape = CollisionShape2D.new()
	_dash_shape.shape = dash_rect
	_dash_hitbox.add_child(_dash_shape)
	add_child(_dash_hitbox)
	_dash_hitbox.set_active(false)
	_update_body_shapes()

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
	heart.position = Vector2(0.0, -STAND_SIZE.y * 0.5)
	heart.visible = false
	rig.add_child(heart)

	flash = FlashOnHitComponent.new()
	flash.target = rig
	add_child(flash)

	shield_visual = ShieldVisual.new()
	shield_visual.player = self
	shield_visual.use_parent_material = true
	shield_visual.position = Vector2(0.0, -STAND_SIZE.y * 0.5)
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
		coyote_timer = Balance.COYOTE_TIME
		jumps_used = 0
		air_dash_available = true
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)
		# If you fall off a ledge without jumping, the next jump counts as a double jump
		if coyote_timer <= 0.0 and jumps_used == 0:
			jumps_used = 1
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = Balance.JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	dash_cooldown_timer = maxf(0.0, dash_cooldown_timer - delta)
	dash_iframe_timer = maxf(0.0, dash_iframe_timer - delta)
	iframe_timer = maxf(0.0, iframe_timer - delta)
	stun_timer = maxf(0.0, stun_timer - delta)
	health.invulnerable = invincible or iframe_timer > 0.0
	# The dash does not use `invulnerable`: it dodges by damage kind (stage 1 = bullets only)
	hurtbox.dodge_kinds = stats.dash_dodged_kinds() if dash_iframe_timer > 0.0 else NO_DODGE_KINDS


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
	var crouch_factor: float = Balance.CROUCH_SPEED_FACTOR if crouching else 1.0
	velocity_component.speed_multiplier = external_speed_multiplier * weapon_speed_multiplier * crouch_factor
	velocity_component.move_horizontal(self, horizontal_input(), delta)


## Jumps if a jump is buffered and (coyote time, or propulsion in the air).
func try_jump() -> bool:
	if jump_buffer_timer <= 0.0 or stun_timer > 0.0:
		return false
	if coyote_timer > 0.0:
		_do_jump()
		jumps_used = 1
		return true
	if jumps_used < 2 and _try_propel():
		jumps_used = 2
		return true
	return false


func _do_jump() -> void:
	velocity.y = stats.jump_velocity() * jump_multiplier
	coyote_timer = 0.0
	jump_buffer_timer = 0.0
	AudioManager.play_sfx(&"jump", -6.0, 1.0, 0.05)
	Events.player_jumped.emit()


## Propulsion: a short, variable boost in the air. Fixed energy cost per use.
func _try_propel() -> bool:
	if not stats.propulsion_unlocked():
		return false
	jump_buffer_timer = 0.0
	if not energy.try_spend(stats.propulsion_cost()):
		return false
	velocity.y = stats.propulsion_velocity() * jump_multiplier
	AudioManager.play_sfx(&"jump", -4.0, 1.3, 0.05)
	Events.player_propelled.emit(stats.propulsion_level)
	return true


## Starts a dash if the button was pressed and it is available. Returns true if the state changed.
func try_dash() -> bool:
	if not Input.is_action_just_pressed("dash"):
		return false
	if not stats.dash_unlocked():
		return false
	if dash_cooldown_timer > 0.0 or stun_timer > 0.0:
		return false
	if not is_on_floor() and not air_dash_available:
		return false
	if not energy.try_spend(Balance.DASH_ENERGY_COST):
		return false
	var axis: float = Input.get_axis("move_left", "move_right")
	var direction: float = signf(axis) if absf(axis) > Balance.DASH_INPUT_DEADZONE else float(facing)
	machine.transition_to(&"dash", {"direction": direction})
	return true


## Called by the dash state when the dash starts: arms the stage effects.
func begin_dash() -> void:
	if stats.dash_deals_damage():
		_dash_hitbox.burn_dps = Balance.DASH_BURN_DPS if stats.dash_ignites() else 0.0
		_dash_hitbox.burn_duration = Balance.DASH_BURN_DURATION if stats.dash_ignites() else 0.0
		_dash_hitbox.set_active(true)
	Events.dash_used.emit(stats.dash_stage)


## Called by the dash state when the dash ends.
func end_dash() -> void:
	_dash_hitbox.set_active(false)


func can_stand() -> bool:
	return not test_move(global_transform, Vector2(0.0, -(STAND_SIZE.y - CROUCH_SIZE.y)))


func set_crouching(value: bool) -> void:
	if value == crouching:
		return
	if not value and not can_stand():
		return  # Low ceiling: stays crouched
	crouching = value
	_update_body_shapes()
	arm.position = SHOULDER_CROUCH if crouching else SHOULDER_STAND


## Resizes the world body, the hurtbox and the dash hitbox to the current pose.
func _update_body_shapes() -> void:
	var size: Vector2 = CROUCH_SIZE if crouching else STAND_SIZE
	var center: Vector2 = Vector2(0.0, -size.y * 0.5)
	(_body_shape.shape as RectangleShape2D).size = size
	_body_shape.position = center
	(_hurtbox_shape.shape as RectangleShape2D).size = size * Balance.PLAYER_HURTBOX_SCALE
	_hurtbox_shape.position = center
	(_dash_shape.shape as RectangleShape2D).size = size * DASH_HITBOX_SCALE
	_dash_shape.position = center
	if heart != null:
		heart.position = center


func update_visual() -> void:
	visual.set_pose(absf(velocity.x) > PlayerVisual.MOVING_SPEED_THRESHOLD and is_on_floor(),
			crouching, not is_on_floor(), velocity.y, machine.is_in(&"dash"))


# --------------------------------------------------------------------- Damage
func _on_hurt(_applied: int, hitbox: HitboxComponent) -> void:
	var dir: float = signf(global_position.x - hitbox.global_position.x)
	if dir == 0.0:
		dir = float(-facing)
	velocity = Vector2(dir * Balance.KNOCKBACK_X, Balance.KNOCKBACK_Y)
	stun_timer = Balance.HIT_STUN


func _on_hit_received(amount: int, source_kind: StringName) -> void:
	Events.player_hit.emit(amount, source_kind)


func _on_dodged(_hitbox: HitboxComponent) -> void:
	Events.bullet_dodged_with_dash.emit()


func _on_damaged(amount: int) -> void:
	iframe_timer = Balance.HIT_IFRAMES
	flash.flash()
	flash.start_blink(Balance.HIT_IFRAMES)
	AudioManager.play_sfx(&"hurt")
	Events.player_damaged.emit(amount)
	Events.camera_shake_requested.emit(SHAKE_ON_HIT, SHAKE_TIME)


## Damage that does not come from a hitbox (falling into a pit). Ignores i-frames and the shield.
## Returns the damage applied (0 while the invincibility powerup is active).
func take_environment_damage(amount: int, source_kind: StringName) -> int:
	if invincible or is_dead:
		return 0
	iframe_timer = 0.0
	dash_iframe_timer = 0.0
	health.invulnerable = false
	Events.player_hit.emit(amount, source_kind)
	return health.take_damage(amount)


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
	iframe_timer = maxf(iframe_timer, Balance.SHIELD_IFRAMES)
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


## Respawns at `at_position` with full health and energy, no shield and blinking invulnerability.
## Weapons are kept.
func revive(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	is_dead = false
	health.setup(stats.max_health())
	shield.setup(Balance.PLAYER_MAX_SHIELD, 0, Balance.SHIELD_OVERCHARGE_EXTRA)
	energy.setup(stats.max_energy())
	rig.rotation = 0.0
	rig.modulate = Color.WHITE
	arm.visible = true
	jumps_used = 0
	dash_cooldown_timer = 0.0
	dash_iframe_timer = 0.0
	iframe_timer = Balance.RESPAWN_IFRAMES
	flash.start_blink(Balance.RESPAWN_IFRAMES)
	machine.transition_to(&"ground")


# ------------------------------------------------------------------- Stats API
## Restores health points (a heart pickup, a powerup).
func heal(amount: int) -> void:
	health.heal(amount)


## Restores energy points. Returns the points actually added.
func restore_energy(amount: int) -> int:
	return energy.restore(amount)


## Adds shield in percent. Without `allow_overcharge` the total stays at 100 %.
## Returns the percent actually added.
func add_shield_percent(percent: int, allow_overcharge: bool = false) -> int:
	return shield.add_percent(percent, allow_overcharge)


## Double Shield pickup: fills the base layer and the purple layer (200 %).
func grant_double_shield() -> int:
	return shield.add_percent(Balance.DOUBLE_SHIELD_PERCENT, true)


## Re-reads `stats` (called when a level changes): capacities and energy regeneration.
func _apply_stats() -> void:
	if health.max_health != stats.max_health():
		health.set_max_health(stats.max_health())
	if energy.max_energy != stats.max_energy():
		energy.set_max_energy(stats.max_energy())
	_apply_energy_regen()


func _apply_energy_regen() -> void:
	energy.regen_per_second = Balance.ENERGY_REGEN_PER_SECOND if stats.energy_regen_enabled() else 0.0
	energy.regen_delay = Balance.ENERGY_REGEN_DELAY
