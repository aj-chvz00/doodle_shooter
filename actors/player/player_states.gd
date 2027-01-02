class_name PlayerStates
extends RefCounted
## Player states (use the reusable StateMachine from common/state_machine).
## ground: on floor (idle/run/crouch) | air: jump/fall/propulsion | dash | dead | vehicle.

const DEAD_FRICTION: float = 600.0
const DEAD_ROTATION_DEGREES: float = 80.0
const DEAD_FADE_ALPHA: float = 0.6
const DEAD_ANIM_TIME: float = 0.4
const DEAD_BOUNCE_Y: float = -420.0


class GroundState extends State:
	func physics_update(delta: float) -> void:
		var player: Player = actor as Player
		player.set_crouching(Input.is_action_pressed("crouch"))
		if player.try_dash():
			return
		player.apply_run(delta)
		player.try_jump()
		player.velocity_component.apply_gravity(player, delta)
		player.move_and_slide()
		player.update_visual()
		if not player.is_on_floor():
			finished.emit(&"air", {})


class AirState extends State:
	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		(actor as Player).set_crouching(false)

	func physics_update(delta: float) -> void:
		var player: Player = actor as Player
		player.set_crouching(false)
		if player.try_dash():
			return
		player.apply_run(delta)
		# Variable jump: releasing the button cuts the ascent short
		if Input.is_action_just_released("jump") and player.velocity.y < 0.0:
			player.velocity.y *= Balance.JUMP_CUT_FACTOR
		player.try_jump()  # Coyote time / propulsion
		var gravity_scale: float = 1.0 if player.velocity.y < 0.0 else Balance.FALL_GRAVITY_SCALE
		player.velocity_component.apply_gravity(player, delta, gravity_scale)
		player.move_and_slide()
		player.update_visual()
		if player.is_on_floor():
			finished.emit(&"ground", {})


class DashState extends State:
	var _direction: float = 1.0
	var _time_left: float = 0.0

	func enter(_previous: StringName, data: Dictionary = {}) -> void:
		var player: Player = actor as Player
		_direction = float(data.get("direction", 1.0))
		_time_left = player.stats.dash_duration()
		player.dash_cooldown_timer = Balance.DASH_COOLDOWN
		player.dash_iframe_timer = _time_left + Balance.DASH_IFRAME_TAIL
		if not player.is_on_floor():
			player.air_dash_available = false
		player.set_crouching(false)
		player.velocity = Vector2(_direction * Balance.DASH_SPEED, 0.0)
		player.begin_dash()
		AudioManager.play_sfx(&"dash", -4.0)

	func exit() -> void:
		var player: Player = actor as Player
		player.velocity.x *= Balance.DASH_EXIT_SPEED_FACTOR
		player.end_dash()

	func physics_update(delta: float) -> void:
		var player: Player = actor as Player
		_time_left -= delta
		player.velocity = Vector2(_direction * Balance.DASH_SPEED, 0.0)
		player.move_and_slide()
		player.update_visual()
		if _time_left <= 0.0:
			finished.emit(&"ground" if player.is_on_floor() else &"air", {})


class DeadState extends State:
	var _tween: Tween

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var player: Player = actor as Player
		player.set_crouching(false)
		player.velocity = Vector2(float(-player.facing) * 120.0, PlayerStates.DEAD_BOUNCE_Y)
		player.arm.visible = false
		player.visual.set_pose(false, false, true, 0.0, false)
		_tween = create_tween().set_parallel(true)
		_tween.tween_property(player.rig, "rotation", deg_to_rad(PlayerStates.DEAD_ROTATION_DEGREES) * float(-player.facing), PlayerStates.DEAD_ANIM_TIME)
		_tween.tween_property(player.rig, "modulate:a", PlayerStates.DEAD_FADE_ALPHA, PlayerStates.DEAD_ANIM_TIME)

	func exit() -> void:
		if _tween != null:
			_tween.kill()

	func physics_update(delta: float) -> void:
		var player: Player = actor as Player
		player.velocity_component.apply_gravity(player, delta)
		player.velocity.x = move_toward(player.velocity.x, 0.0, PlayerStates.DEAD_FRICTION * delta)
		player.move_and_slide()


class VehicleState extends State:
	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var player: Player = actor as Player
		player.velocity = Vector2.ZERO
		player.set_crouching(false)
		player.set_body_active(false)
		if player.in_vehicle != null:
			Events.vehicle_entered.emit(player.in_vehicle.data.display_name)

	func exit() -> void:
		var player: Player = actor as Player
		player.set_body_active(true)
		Events.vehicle_exited.emit()

	func physics_update(_delta: float) -> void:
		var player: Player = actor as Player
		if player.in_vehicle != null and is_instance_valid(player.in_vehicle):
			player.global_position = player.in_vehicle.seat_global()
		else:
			player.in_vehicle = null
			player.exit_vehicle()
