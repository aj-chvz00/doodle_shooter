class_name BaseBoss
extends CharacterBody2D
## Base boss. State machine: waiting -> intro -> fight <-> attack, with
## phase_change when health drops below certain thresholds, and dead (exaggerated defeat).
## Emits the HUD events (boss_spawned, boss_health_changed, boss_phase_changed,
## boss_dialogue, boss_defeated). Variants override the "virtual" methods
## (dialogue, attacks, movement and drawing). Uses EnemyData for health and resistances.

const GRAVITY: float = 1800.0
const MAX_FALL_SPEED: float = 1100.0
const ACCELERATION: float = 1600.0
const FRICTION: float = 1400.0
const GROUND_SIZE: Vector2 = Vector2(28.0, 52.0)
const HURTBOX_SCALE: float = 0.9
const CONTACT_SCALE: float = 0.8
const CONTACT_TICK: float = 0.6
const CHEST_OFFSET: Vector2 = Vector2(0.0, -28.0)
const SHOULDER_OFFSET: Vector2 = Vector2(4.0, -30.0)
const ACTIVATION_DISTANCE: float = 950.0
const FLASH_STEP: float = 0.08

var data: EnemyData
var facing: int = -1
var phase: int = 1
var attack_id: StringName = &""
var attack_cooldown_left: float = 1.0
var aim_direction: Vector2 = Vector2.LEFT
var aim_locked: bool = false
var is_telegraphing: bool = false
var telegraph_ratio: float = 0.0
var shake_offset: Vector2 = Vector2.ZERO
var body_size: Vector2 = GROUND_SIZE

var health: HealthComponent
var hurtbox: HurtboxComponent
var flash: FlashOnHitComponent
var drops: DropComponent
var runner: PatternRunner
var machine: StateMachine
var contact_hitbox: HitboxComponent

var _target: Player
var _center: Vector2 = Vector2.ZERO
var _anim_time: float = 0.0


func setup(boss_data: EnemyData) -> void:
	data = boss_data


func _ready() -> void:
	if data == null:
		push_error("BaseBoss has no EnemyData")
		queue_free()
		return
	add_to_group("bosses")
	collision_layer = 0
	collision_mask = Layers.WORLD
	body_size = GROUND_SIZE * data.body_scale
	_center = Vector2(0.0, -body_size.y * 0.5)
	_build_components()
	_build_extra()
	machine.setup(self)
	material = DoodleDraw.shared_boil_material()


func _build_components() -> void:
	var body_shape: RectangleShape2D = RectangleShape2D.new()
	body_shape.size = body_size
	var body_collider: CollisionShape2D = CollisionShape2D.new()
	body_collider.shape = body_shape
	body_collider.position = _center
	add_child(body_collider)

	health = HealthComponent.new()
	health.setup(data.max_health)
	add_child(health)
	health.died.connect(_on_died)
	health.health_changed.connect(_on_health_changed)

	hurtbox = HurtboxComponent.new()
	hurtbox.health = health
	hurtbox.enemy_data = data
	hurtbox.collision_layer = Layers.ENEMY
	hurtbox.collision_mask = 0
	var hurt_shape: RectangleShape2D = RectangleShape2D.new()
	hurt_shape.size = body_size * HURTBOX_SCALE
	var hurt_collider: CollisionShape2D = CollisionShape2D.new()
	hurt_collider.shape = hurt_shape
	hurt_collider.position = _center
	hurtbox.add_child(hurt_collider)
	add_child(hurtbox)
	hurtbox.hurt.connect(_on_hurt)

	if data.contact_damage > 0:
		contact_hitbox = HitboxComponent.new()
		contact_hitbox.damage = data.contact_damage
		contact_hitbox.source_kind = DamageSource.CONTACT
		contact_hitbox.tick_interval = CONTACT_TICK
		contact_hitbox.collision_layer = 0
		contact_hitbox.collision_mask = Layers.PLAYER
		var contact_shape: RectangleShape2D = RectangleShape2D.new()
		contact_shape.size = body_size * CONTACT_SCALE
		var contact_collider: CollisionShape2D = CollisionShape2D.new()
		contact_collider.shape = contact_shape
		contact_collider.position = _center
		contact_hitbox.add_child(contact_collider)
		add_child(contact_hitbox)

	flash = FlashOnHitComponent.new()
	flash.target = self
	add_child(flash)
	drops = DropComponent.new()
	drops.setup_from(data)
	add_child(drops)
	runner = PatternRunner.new()
	add_child(runner)

	machine = StateMachine.new()
	add_child(machine)
	machine.add_state(&"waiting", BossStates.WaitingState.new())
	machine.add_state(&"intro", BossStates.IntroState.new())
	machine.add_state(&"fight", BossStates.FightState.new())
	machine.add_state(&"attack", BossStates.AttackState.new())
	machine.add_state(&"phase_change", BossStates.PhaseChangeState.new())
	machine.add_state(&"dead", BossStates.DeadState.new())
	machine.initial_state = &"waiting"


# ------------------------------------------------------------ Virtual methods
func _build_extra() -> void:
	pass


func boss_name() -> String:
	return data.display_name


func intro_lines() -> PackedStringArray:
	return PackedStringArray()


func phase_lines(_new_phase: int) -> PackedStringArray:
	return PackedStringArray()


func defeat_lines() -> PackedStringArray:
	return PackedStringArray()


## Health thresholds (0-1) that start phase 2, 3...
func phase_thresholds() -> PackedFloat32Array:
	return PackedFloat32Array([0.66, 0.33])


func pick_attack() -> StringName:
	return &"default"


func telegraph_time_for(_id: StringName) -> float:
	return 1.0


func recover_time_for(_id: StringName) -> float:
	return 0.8


func cooldown_for(_phase: int) -> float:
	return 2.0


func on_attack_start(_id: StringName) -> void:
	pass


func on_telegraph_tick(_id: StringName, _ratio: float) -> void:
	pass


func perform_attack(_id: StringName) -> void:
	pass


func on_attack_end() -> void:
	aim_locked = false


## Movement while not attacking.
func fight_move(delta: float) -> void:
	stop(delta)


## Body (drawn facing +X; `facing` mirrors it).
func _draw_boss_body() -> void:
	pass


## Weapons, coin, warnings (not mirrored; normal local coordinates).
func _draw_boss_front() -> void:
	pass


func muzzle_position() -> Vector2:
	return shoulder_global() + aim_direction * 40.0


# ------------------------------------------------------------ Utilities
func get_target() -> Player:
	if _target == null or not is_instance_valid(_target):
		_target = get_tree().get_first_node_in_group("player") as Player
	if _target == null or _target.is_dead:
		return null
	return _target


func target_chest() -> Vector2:
	var target: Player = get_target()
	return target.global_position + CHEST_OFFSET if target != null else global_position + aim_direction * 100.0


func target_distance() -> float:
	var target: Player = get_target()
	return global_position.distance_to(target.global_position) if target != null else INF


func face_target() -> void:
	var target: Player = get_target()
	if target != null and absf(target.global_position.x - global_position.x) > 2.0:
		facing = 1 if target.global_position.x > global_position.x else -1


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)


func walk(direction: float, speed: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, direction * speed, ACCELERATION * delta)


func stop(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


func shoulder_global() -> Vector2:
	return global_position + Vector2(float(facing) * SHOULDER_OFFSET.x, SHOULDER_OFFSET.y) * data.body_scale


func update_aim() -> void:
	if aim_locked or get_target() == null:
		return
	var to_target: Vector2 = target_chest() - shoulder_global()
	if to_target.length() > 1.0:
		aim_direction = to_target.normalized()


func set_contact_active(active: bool) -> void:
	if contact_hitbox != null:
		contact_hitbox.set_active(active)


func clear_enemy_bullets() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemy_bullets"):
		node.queue_free()


## Officially starts the fight: the HUD health bar appears.
func begin_fight() -> void:
	Events.boss_spawned.emit(boss_name(), health.max_health)
	Events.boss_health_changed.emit(health.current_health, health.max_health)


# ------------------------------------------------------------ Signals
func _on_hurt(_applied: int, _hitbox: HitboxComponent) -> void:
	flash.flash()
	AudioManager.play_sfx(&"hit", -8.0, 0.8, 0.1)


func _on_health_changed(current: int, maximum: int) -> void:
	if machine == null:
		return
	Events.boss_health_changed.emit(current, maximum)
	if health.is_dead:
		return
	var new_phase: int = _phase_for_ratio(float(current) / float(maxi(maximum, 1)))
	if new_phase > phase and (machine.is_in(&"fight") or machine.is_in(&"attack")):
		phase = new_phase
		Events.boss_phase_changed.emit(phase)
		machine.transition_to(&"phase_change")


func _phase_for_ratio(ratio: float) -> int:
	var result: int = 1
	for threshold: float in phase_thresholds():
		if ratio <= threshold:
			result += 1
	return result


func _on_died() -> void:
	machine.transition_to(&"dead")


func _finish_defeat() -> void:
	queue_free()


# ------------------------------------------------------------ Drawing
func _process(delta: float) -> void:
	_anim_time += delta
	queue_redraw()


func _draw() -> void:
	if data == null:
		return
	draw_set_transform(shake_offset, 0.0, Vector2(float(facing), 1.0))
	_draw_boss_body()
	draw_set_transform(shake_offset, 0.0, Vector2.ONE)
	_draw_boss_front()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
