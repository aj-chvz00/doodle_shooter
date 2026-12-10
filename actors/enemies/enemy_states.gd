class_name EnemyStates
extends RefCounted
## Estados de los enemigos (StateMachine reutilizable):
## patrol -> alert -> attack -> alert ...  |  flee (huida)  |  dead (muerte).

const ALERT_REACTION_TIME: float = 0.35
const LOSE_TARGET_TIME: float = 2.5
const LOSE_RANGE_FACTOR: float = 1.4
const FLEE_TIME: float = 1.0
const FLEE_SPEED_FACTOR: float = 1.3
const FLEE_EXIT_FACTOR: float = 1.5
const DEATH_FADE_TIME: float = 0.5
const DEATH_ROTATION_DEGREES: float = 90.0


class PatrolState extends State:
	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.is_telegraphing = false
		enemy.aim_direction = Vector2(float(enemy.facing), 0.0)

	func physics_update(delta: float) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.apply_gravity(delta)
		enemy.patrol_move(delta)
		enemy.aim_direction = Vector2(float(enemy.facing), 0.0)
		enemy.move_and_slide()
		if enemy.get_target() != null and enemy.target_distance() <= enemy.data.detect_range and enemy.can_see_target():
			finished.emit(&"alert", {})


class AlertState extends State:
	var _reaction: float = 0.0
	var _lost_time: float = 0.0

	func enter(previous: StringName, _data: Dictionary = {}) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.is_telegraphing = false
		if previous == &"patrol":
			_reaction = EnemyStates.ALERT_REACTION_TIME
			enemy.show_alert_marker()
		else:
			_reaction = 0.0
		_lost_time = 0.0

	func physics_update(delta: float) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.apply_gravity(delta)
		enemy.attack_cooldown_left = maxf(0.0, enemy.attack_cooldown_left - delta)
		if enemy.get_target() == null:
			finished.emit(&"patrol", {})
			return
		enemy.face_target()
		enemy.update_aim()
		var distance: float = enemy.target_distance()
		var sees: bool = enemy.can_see_target()
		if distance > enemy.data.detect_range * EnemyStates.LOSE_RANGE_FACTOR:
			finished.emit(&"patrol", {})
			return
		_lost_time = 0.0 if sees else _lost_time + delta
		if _lost_time > EnemyStates.LOSE_TARGET_TIME:
			finished.emit(&"patrol", {})
			return
		_reaction -= delta
		if _reaction > 0.0:
			enemy.stop(delta)
			enemy.move_and_slide()
			return
		if enemy.data.min_distance > 0.0 and distance < enemy.data.min_distance:
			finished.emit(&"flee", {})
			return
		if enemy.attack_cooldown_left <= 0.0 and distance <= enemy.data.attack_range and sees:
			finished.emit(&"attack", {})
			return
		enemy.alert_move(delta, distance)
		enemy.move_and_slide()


class AttackState extends State:
	# Fases: 0 = aviso (telegrafía), 1 = ataque sostenido, 2 = recuperación
	var _phase: int = 0
	var _time: float = 0.0
	var _tick: float = 0.0

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		_phase = 0
		_time = 0.0
		_tick = 0.0
		enemy.is_telegraphing = true
		enemy.telegraph_ratio = 0.0
		enemy.on_telegraph_start()

	func exit() -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.is_telegraphing = false
		enemy.on_attack_end()

	func physics_update(delta: float) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.apply_gravity(delta)
		enemy.stop(delta)
		if enemy.get_target() == null:
			finished.emit(&"patrol", {})
			return
		_time += delta
		match _phase:
			0:
				enemy.face_target()
				enemy.update_aim()
				var duration: float = enemy.data.telegraph_time
				enemy.telegraph_ratio = 1.0 if duration <= 0.0 else clampf(_time / duration, 0.0, 1.0)
				enemy.on_telegraph_tick(enemy.telegraph_ratio)
				if _time >= duration:
					enemy.is_telegraphing = false
					_time = 0.0
					if enemy.attack_channel_time > 0.0:
						_phase = 1
					else:
						enemy._perform_attack()
						_phase = 2
			1:
				enemy.face_target()
				enemy.update_aim()
				_tick -= delta
				if _tick <= 0.0:
					enemy._perform_attack()
					_tick = enemy.attack_tick_interval
				if _time >= enemy.attack_channel_time:
					_time = 0.0
					_phase = 2
			_:
				if _time >= enemy.data.recover_time:
					enemy.attack_cooldown_left = enemy.data.attack_cooldown
					finished.emit(&"alert", {})
		enemy.move_and_slide()


class FleeState extends State:
	var _time: float = 0.0

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		_time = 0.0

	func physics_update(delta: float) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.apply_gravity(delta)
		var target: Player = enemy.get_target()
		if target == null:
			finished.emit(&"patrol", {})
			return
		enemy.face_target()
		enemy.update_aim()
		var away: int = -1 if target.global_position.x > enemy.global_position.x else 1
		if enemy.has_ground_ahead(away) and not enemy.is_on_wall():
			enemy.walk(float(away), EnemyStates.FLEE_SPEED_FACTOR, delta)
		else:
			enemy.stop(delta)
		enemy.move_and_slide()
		_time += delta
		if _time >= EnemyStates.FLEE_TIME or enemy.target_distance() > enemy.data.min_distance * EnemyStates.FLEE_EXIT_FACTOR:
			finished.emit(&"alert", {})


class DeadState extends State:
	var _tween: Tween

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.is_telegraphing = false
		enemy.modulate = Color.WHITE
		enemy.runner.clear()
		enemy.hurtbox.set_enabled(false)
		enemy.set_contact_active(false)
		enemy.drops.drop(enemy.global_position + Vector2(0.0, -BaseEnemy.DROP_HEIGHT))
		# The carried weapon drops at the feet (pickups hover above their origin)
		enemy.drops.drop_weapon(enemy.global_position)
		Events.enemy_killed.emit(enemy.data, enemy.global_position)
		AudioManager.play_sfx(&"death", -4.0)
		enemy.velocity = BaseEnemy.DEATH_HOP + Vector2(float(-enemy.facing) * BaseEnemy.DEATH_PUSH, 0.0)
		_tween = enemy.create_tween().set_parallel(true)
		_tween.tween_property(enemy, "rotation", deg_to_rad(EnemyStates.DEATH_ROTATION_DEGREES) * float(-enemy.facing), EnemyStates.DEATH_FADE_TIME)
		_tween.tween_property(enemy, "modulate:a", 0.0, EnemyStates.DEATH_FADE_TIME)
		_tween.chain().tween_callback(enemy.queue_free)

	func exit() -> void:
		if _tween != null:
			_tween.kill()

	func physics_update(delta: float) -> void:
		var enemy: BaseEnemy = actor as BaseEnemy
		enemy.velocity.y = minf(enemy.velocity.y + BaseEnemy.GRAVITY * delta, BaseEnemy.MAX_FALL_SPEED)
		enemy.velocity.x = move_toward(enemy.velocity.x, 0.0, BaseEnemy.FRICTION * delta)
		enemy.move_and_slide()
