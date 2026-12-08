class_name BossStates
extends RefCounted
## Estados del jefe: waiting (espera al jugador), intro (diálogo cómico), fight
## (se mueve), attack (aviso -> disparo -> recuperación), phase_change y dead.

const INTRO_LINE_TIME: float = 2.6
const PHASE_CHANGE_TIME: float = 1.4
const PHASE_SHAKE: float = 8.0
const PHASE_SHAKE_TIME: float = 0.4
const DEATH_SLOWMO_SCALE: float = 0.3
const DEATH_SLOWMO_REAL_TIME: float = 1.8
const DEATH_POP_INTERVAL: float = 0.18
const DEATH_POP_RADIUS: float = 70.0
const DEATH_POP_SPREAD: Vector2 = Vector2(60.0, 80.0)
const DEATH_FINAL_RADIUS: float = 220.0
const DEATH_COIN_BURST: int = 25
const DEATH_SHAKE_AMPLITUDE: float = 4.0
const DEATH_SHAKE_STRENGTH: float = 12.0
const DEATH_FLY_TIME: float = 1.0
const DEATH_FLY_HEIGHT: float = 700.0
const DEATH_SPIN_DEGREES: float = 720.0
const MIN_TIME_SCALE: float = 0.05
const FLASH_ALT_COLOR: Color = Color(1.0, 0.4, 0.4)


class WaitingState extends State:
	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		(actor as BaseBoss).health.invulnerable = true

	func physics_update(delta: float) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.apply_gravity(delta)
		boss.stop(delta)
		boss.move_and_slide()
		if boss.get_target() != null and boss.target_distance() < BaseBoss.ACTIVATION_DISTANCE:
			finished.emit(&"intro", {})


class IntroState extends State:
	var _time: float = 0.0
	var _duration: float = 0.0

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var boss: BaseBoss = actor as BaseBoss
		var lines: PackedStringArray = boss.intro_lines()
		Events.boss_dialogue.emit(lines)
		_time = 0.0
		_duration = float(lines.size()) * BossStates.INTRO_LINE_TIME

	func physics_update(delta: float) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.apply_gravity(delta)
		boss.stop(delta)
		boss.face_target()
		boss.update_aim()
		boss.move_and_slide()
		_time += delta
		if _time >= _duration:
			boss.health.invulnerable = false
			boss.begin_fight()
			finished.emit(&"fight", {})


class FightState extends State:
	func physics_update(delta: float) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.apply_gravity(delta)
		boss.face_target()
		boss.update_aim()
		boss.fight_move(delta)
		boss.move_and_slide()
		boss.attack_cooldown_left -= delta
		if boss.attack_cooldown_left <= 0.0 and boss.get_target() != null:
			finished.emit(&"attack", {})


class AttackState extends State:
	var _phase: int = 0  # 0 = aviso, 1 = recuperación
	var _time: float = 0.0

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.attack_id = boss.pick_attack()
		boss.is_telegraphing = true
		boss.telegraph_ratio = 0.0
		_phase = 0
		_time = 0.0
		boss.on_attack_start(boss.attack_id)

	func exit() -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.is_telegraphing = false
		boss.on_attack_end()

	func physics_update(delta: float) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.apply_gravity(delta)
		boss.stop(delta)
		if boss.get_target() == null:
			finished.emit(&"fight", {})
			return
		_time += delta
		if _phase == 0:
			boss.face_target()
			boss.update_aim()
			var duration: float = boss.telegraph_time_for(boss.attack_id)
			boss.telegraph_ratio = 1.0 if duration <= 0.0 else clampf(_time / duration, 0.0, 1.0)
			boss.on_telegraph_tick(boss.attack_id, boss.telegraph_ratio)
			if _time >= duration:
				boss.is_telegraphing = false
				boss.perform_attack(boss.attack_id)
				_phase = 1
				_time = 0.0
		elif _time >= boss.recover_time_for(boss.attack_id):
			boss.attack_cooldown_left = boss.cooldown_for(boss.phase)
			finished.emit(&"fight", {})
		boss.move_and_slide()


class PhaseChangeState extends State:
	var _time: float = 0.0

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var boss: BaseBoss = actor as BaseBoss
		_time = 0.0
		boss.health.invulnerable = true
		boss.runner.clear()
		boss.clear_enemy_bullets()
		boss.flash.flash()
		Events.boss_dialogue.emit(boss.phase_lines(boss.phase))
		Events.camera_shake_requested.emit(BossStates.PHASE_SHAKE, BossStates.PHASE_SHAKE_TIME)
		AudioManager.play_sfx(&"powerup", -2.0, 0.6)

	func physics_update(delta: float) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.apply_gravity(delta)
		boss.stop(delta)
		boss.face_target()
		boss.move_and_slide()
		_time += delta
		if _time >= BossStates.PHASE_CHANGE_TIME:
			boss.health.invulnerable = false
			boss.attack_cooldown_left = 0.8
			finished.emit(&"fight", {})


class DeadState extends State:
	var _real_time: float = 0.0
	var _pop_timer: float = 0.0
	var _launched: bool = false
	var _tween: Tween

	func enter(_previous: StringName, _data: Dictionary = {}) -> void:
		var boss: BaseBoss = actor as BaseBoss
		boss.is_telegraphing = false
		boss.health.invulnerable = true
		boss.hurtbox.set_enabled(false)
		boss.set_contact_active(false)
		boss.runner.clear()
		boss.clear_enemy_bullets()
		boss.velocity = Vector2.ZERO
		Events.boss_dialogue.emit(boss.defeat_lines())
		Events.time_scale_requested.emit(BossStates.DEATH_SLOWMO_SCALE)
		Events.camera_shake_requested.emit(BossStates.DEATH_SHAKE_STRENGTH, BossStates.DEATH_SLOWMO_REAL_TIME)

	func exit() -> void:
		if _tween != null:
			_tween.kill()

	func physics_update(delta: float) -> void:
		var boss: BaseBoss = actor as BaseBoss
		if _launched:
			return  # El tween mueve al jefe por los aires
		var real_delta: float = delta / maxf(Engine.time_scale, BossStates.MIN_TIME_SCALE)
		_real_time += real_delta
		boss.velocity.x = 0.0
		boss.apply_gravity(delta)
		boss.move_and_slide()
		boss.shake_offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * BossStates.DEATH_SHAKE_AMPLITUDE
		boss.modulate = Color.WHITE if floori(_real_time / BaseBoss.FLASH_STEP) % 2 == 0 else BossStates.FLASH_ALT_COLOR
		_pop_timer -= real_delta
		if _pop_timer <= 0.0:
			_pop_timer = BossStates.DEATH_POP_INTERVAL
			var offset: Vector2 = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 0.0)) * BossStates.DEATH_POP_SPREAD
			Explosion.spawn(boss.get_parent(), boss.global_position + Vector2(0.0, -40.0) + offset,
					BossStates.DEATH_POP_RADIUS, 0, true, DamageTypes.Type.EXPLOSION, true)
		if _real_time >= BossStates.DEATH_SLOWMO_REAL_TIME:
			_launch(boss)

	func _launch(boss: BaseBoss) -> void:
		_launched = true
		Events.time_scale_requested.emit(1.0)
		boss.shake_offset = Vector2.ZERO
		boss.modulate = Color.WHITE
		var spot: Vector2 = boss.global_position + Vector2(0.0, -40.0)
		Explosion.spawn(boss.get_parent(), spot, BossStates.DEATH_FINAL_RADIUS, 0, true)
		boss.drops.drop(spot)
		for i: int in BossStates.DEATH_COIN_BURST:
			Events.drop_requested.emit(&"coin", spot + Vector2(randf_range(-60.0, 60.0), randf_range(-40.0, 20.0)))
		Events.enemy_killed.emit(boss.data, boss.global_position)
		Events.boss_defeated.emit()
		_tween = boss.create_tween().set_parallel(true)
		_tween.tween_property(boss, "global_position:y", boss.global_position.y - BossStates.DEATH_FLY_HEIGHT, BossStates.DEATH_FLY_TIME).set_ease(Tween.EASE_IN)
		_tween.tween_property(boss, "rotation", deg_to_rad(BossStates.DEATH_SPIN_DEGREES) * float(-boss.facing), BossStates.DEATH_FLY_TIME)
		_tween.chain().tween_callback(boss._finish_defeat)
