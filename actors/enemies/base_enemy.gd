class_name BaseEnemy
extends CharacterBody2D
## Enemigo base. Usa la StateMachine (patrulla, alerta, ataque, huida, muerte),
## HealthComponent, HurtboxComponent con resistencias (EnemyData), DropComponent
## y PatternRunner (bullet hell). Las variantes (actors/enemies/variants/) sobrescriben
## los métodos "virtuales": _draw_accessories, _draw_body, _draw_telegraph,
## alert_move, patrol_move, _perform_attack y los hooks on_telegraph_*.
## Origen = pies (voladores: centro). Se dibuja mirando a +X y se refleja con `facing`.
##
## Attacks: enemies with bullet-hell patterns (drones, mini-bosses) fire their pattern;
## every other enemy fires its weapon through ProjectileSpawner, the same path the
## player uses. The weapon's fire mode defines the volley (see _configure_attack_from_weapon).

const GRAVITY: float = 1800.0
const MAX_FALL_SPEED: float = 1100.0
const ACCELERATION: float = 1600.0
const FRICTION: float = 1400.0
const GROUND_SIZE: Vector2 = Vector2(28.0, 52.0)
const FLYING_SIZE: Vector2 = Vector2(36.0, 30.0)
const HURTBOX_SCALE: float = 0.9
const CONTACT_SCALE: float = 0.8
const CONTACT_TICK: float = 0.6
const CHEST_OFFSET: Vector2 = Vector2(0.0, -28.0)
const EYE_OFFSET: Vector2 = Vector2(0.0, -34.0)
const SHOULDER_OFFSET: Vector2 = Vector2(4.0, -30.0)
const ARM_LENGTH: float = 14.0
const DEFAULT_MUZZLE_REACH: float = 20.0
const PREFERRED_DISTANCE_FACTOR: float = 0.75
const PATROL_SPEED_FACTOR: float = 0.5
const TURN_COOLDOWN: float = 0.5
const LEDGE_FORWARD: float = 22.0
const LEDGE_DOWN: float = 34.0
const ANIM_FPS: float = 8.0
const MOVING_THRESHOLD: float = 12.0
const HEALTH_BAR_WIDTH: float = 40.0
const HEALTH_BAR_HEIGHT: float = 5.0
const HEALTH_BAR_GAP: float = 12.0
const MARKER_FONT_SIZE: int = 26
const MARKER_WIDTH: float = 40.0
const ALERT_MARKER_TIME: float = 0.5
const DEATH_TIME: float = 0.5
const DEATH_HOP: Vector2 = Vector2(0.0, -260.0)
const DEATH_PUSH: float = 80.0
const DROP_HEIGHT: float = 20.0
const WARNING_COLOR: Color = Color(1.0, 0.15, 0.1)
const ALERT_COLOR: Color = Color(1.0, 0.85, 0.1)
const AUTO_VOLLEY_SHOTS: int = 5
const VOLLEY_TAIL_FACTOR: float = 0.5  # Avoids a float-edge extra shot

var data: EnemyData
var facing: int = 1
var aim_direction: Vector2 = Vector2.RIGHT
var aim_locked: bool = false
var is_telegraphing: bool = false
var telegraph_ratio: float = 0.0
var attack_cooldown_left: float = 0.0
var spawn_x: float = 0.0
var patrol_dir: int = 1
var pattern_index: int = 0
var body_size: Vector2 = GROUND_SIZE

# Parámetros que ajustan las variantes
var attack_channel_time: float = 0.0  # > 0 = ataque sostenido (lanzallamas, ráfagas)
var attack_tick_interval: float = 0.1
var attack_sfx: StringName = &"shoot"
var telegraph_sfx: StringName = &"click"
var marker_text: String = "!"

var health: HealthComponent
var hurtbox: HurtboxComponent
var flash: FlashOnHitComponent
var drops: DropComponent
var machine: StateMachine
var runner: PatternRunner
var contact_hitbox: HitboxComponent

var _target: Player
var _center: Vector2 = Vector2.ZERO
var _anim_time: float = 0.0
var _last_step: int = -1
var _marker_time: float = 0.0
var _turn_cooldown: float = 0.0


## Asigna los datos ANTES de añadir el enemigo a la escena.
func setup(enemy_data: EnemyData) -> void:
	data = enemy_data


func _ready() -> void:
	if data == null:
		push_error("BaseEnemy sin EnemyData")
		queue_free()
		return
	add_to_group("enemies")
	collision_layer = 0
	collision_mask = Layers.WORLD
	spawn_x = global_position.x
	body_size = (FLYING_SIZE if data.flying else GROUND_SIZE) * data.body_scale
	_center = Vector2.ZERO if data.flying else Vector2(0.0, -body_size.y * 0.5)
	_build_components()
	_configure_attack_from_weapon()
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
	machine.add_state(&"patrol", EnemyStates.PatrolState.new())
	machine.add_state(&"alert", EnemyStates.AlertState.new())
	machine.add_state(&"attack", EnemyStates.AttackState.new())
	machine.add_state(&"flee", EnemyStates.FleeState.new())
	machine.add_state(&"dead", EnemyStates.DeadState.new())
	machine.initial_state = &"patrol"


# ------------------------------------------------------------ Virtuales
## Ajustes propios de la variante (se llama antes de arrancar la máquina de estados).
func _build_extra() -> void:
	pass


## What one attack does. Enemies with bullet-hell patterns fire their pattern;
## every other enemy fires its weapon through the shared ProjectileSpawner.
func _perform_attack() -> void:
	if data.patterns.is_empty():
		_fire_weapon()
	else:
		_fire_pattern()


func _fire_weapon() -> void:
	var weapon: WeaponData = data.weapon
	var world: Node = get_parent()
	if weapon == null or world == null:
		return
	ProjectileSpawner.fire(world, weapon, muzzle_position(), aim_direction, weapon.damage, false)
	AudioManager.play_sfx(attack_sfx, -4.0, 1.0, 0.05)


func _fire_pattern() -> void:
	var pattern: BulletPattern = current_pattern()
	if pattern == null:
		return
	var muzzle: Vector2 = muzzle_position()
	runner.fire(pattern, muzzle, muzzle + aim_direction * 100.0, self)
	pattern_index += 1
	AudioManager.play_sfx(attack_sfx, -4.0, 1.0, 0.05)


## Derives the volley (shots, rhythm, sound) from the weapon's fire mode, so the
## weapon alone defines how the enemy shoots. Variants may override in _build_extra().
func _configure_attack_from_weapon() -> void:
	var weapon: WeaponData = data.weapon
	if weapon == null or not data.patterns.is_empty():
		return
	attack_sfx = weapon.sfx_id
	var shots: int = 1
	var interval: float = weapon.shot_interval()
	match weapon.fire_mode:
		WeaponData.FireMode.BURST:
			shots = maxi(weapon.burst_count, 1)
			interval = weapon.burst_interval
		WeaponData.FireMode.AUTO, WeaponData.FireMode.CONTINUOUS:
			shots = AUTO_VOLLEY_SHOTS
	if shots > 1:
		attack_tick_interval = interval
		attack_channel_time = (float(shots) - VOLLEY_TAIL_FACTOR) * interval


func on_telegraph_start() -> void:
	aim_locked = false
	AudioManager.play_sfx(telegraph_sfx, -10.0, 1.4)


func on_telegraph_tick(_ratio: float) -> void:
	pass


func on_attack_end() -> void:
	aim_locked = false


func draws_weapon_arm() -> bool:
	return data.weapon != null


## Movimiento mientras está alerta (por defecto: acercarse hasta distancia de ataque).
func alert_move(delta: float, distance: float) -> void:
	if data.approaches and data.move_speed > 0.0 and distance > data.attack_range * PREFERRED_DISTANCE_FACTOR:
		var direction: float = float(facing)
		if has_ground_ahead(facing):
			walk(direction, 1.0, delta)
		else:
			stop(delta)
	else:
		stop(delta)


## Movimiento mientras patrulla (por defecto: ir y venir sin caerse).
func patrol_move(delta: float) -> void:
	_turn_cooldown = maxf(0.0, _turn_cooldown - delta)
	if not data.patrols or data.move_speed <= 0.0:
		stop(delta)
		return
	var offset: float = global_position.x - spawn_x
	var beyond: bool = absf(offset) > data.patrol_range and signf(offset) == float(patrol_dir)
	var ledge: bool = is_on_floor() and not has_ground_ahead(patrol_dir)
	if _turn_cooldown <= 0.0 and (is_on_wall() or beyond or ledge):
		patrol_dir = -patrol_dir
		_turn_cooldown = TURN_COOLDOWN
	facing = patrol_dir
	walk(float(patrol_dir), PATROL_SPEED_FACTOR, delta)


# ------------------------------------------------------------ Utilidades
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


func can_see_target() -> bool:
	if get_target() == null:
		return false
	var from: Vector2 = global_position + (Vector2.ZERO if data.flying else EYE_OFFSET * data.body_scale)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, target_chest(), Layers.WORLD)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func has_ground_ahead(direction: int) -> bool:
	var from: Vector2 = global_position + Vector2(float(direction) * LEDGE_FORWARD, -4.0)
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(from, from + Vector2(0.0, LEDGE_DOWN), Layers.WORLD)
	return not get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL_SPEED)


func walk(direction: float, speed_scale: float, delta: float) -> void:
	velocity.x = move_toward(velocity.x, direction * data.move_speed * speed_scale, ACCELERATION * delta)


func stop(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, FRICTION * delta)


func shoulder_global() -> Vector2:
	return global_position + Vector2(float(facing) * SHOULDER_OFFSET.x, SHOULDER_OFFSET.y) * data.body_scale


func muzzle_position() -> Vector2:
	var reach: float = DEFAULT_MUZZLE_REACH
	if data.weapon != null:
		reach = data.weapon.muzzle_offset.x * data.body_scale
	return shoulder_global() + aim_direction * (ARM_LENGTH * data.body_scale + reach)


func update_aim() -> void:
	if aim_locked or get_target() == null:
		return
	var to_target: Vector2 = target_chest() - shoulder_global()
	if to_target.length() > 1.0:
		aim_direction = to_target.normalized()


func current_pattern() -> BulletPattern:
	if data.patterns.is_empty():
		return null
	return data.patterns[pattern_index % data.patterns.size()] as BulletPattern


func show_alert_marker() -> void:
	_marker_time = ALERT_MARKER_TIME


func set_contact_active(active: bool) -> void:
	if contact_hitbox != null:
		contact_hitbox.set_active(active)


# ------------------------------------------------------------ Señales
func _on_hurt(_applied: int, _hitbox: HitboxComponent) -> void:
	flash.flash()
	AudioManager.play_sfx(&"hit", -8.0, 1.0, 0.1)
	if machine.is_in(&"patrol"):
		machine.transition_to(&"alert")


func _on_health_changed(_current: int, _maximum: int) -> void:
	queue_redraw()


func _on_died() -> void:
	machine.transition_to(&"dead")


# ------------------------------------------------------------ Dibujo
func _process(delta: float) -> void:
	_anim_time += delta
	_marker_time = maxf(0.0, _marker_time - delta)
	var step: int = floori(_anim_time * ANIM_FPS)
	if step != _last_step or is_telegraphing or _marker_time > 0.0 or machine.is_in(&"dead"):
		_last_step = step
		queue_redraw()


func _draw() -> void:
	if data == null:
		return
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(float(facing), 1.0))
	_draw_body()
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if draws_weapon_arm():
		_draw_weapon_arm()
	if is_telegraphing:
		_draw_telegraph()
	_draw_health_bar()


## Cuerpo por defecto: humanoide con accesorios de variante.
func _draw_body() -> void:
	_draw_humanoid()


func _draw_humanoid() -> void:
	var s: float = data.body_scale
	var outline: Color = DoodleDraw.OUTLINE_COLOR
	var head_y: float = -44.0 * s
	var hip_y: float = -17.0 * s
	var neck_y: float = head_y + 10.0 * s
	var w: float = 9.0 * s
	var moving: bool = absf(velocity.x) > MOVING_THRESHOLD and is_on_floor()
	var frame: int = (floori(_anim_time * ANIM_FPS) % 4) if moving else 0
	var hip: Vector2 = Vector2(0.0, hip_y)
	for i: int in 2:
		var foot: Vector2 = Vector2(-6.0 + 12.0 * float(i), 0.0) * s
		if not is_on_floor():
			foot = Vector2(-5.0 + 12.0 * float(i), -4.0) * s
		elif moving:
			var phase: float = float(frame) * TAU / 4.0 + PI * float(i)
			foot = Vector2(sin(phase) * 12.0, -maxf(0.0, cos(phase)) * 6.0) * s
		var knee: Vector2 = hip.lerp(foot, 0.5) + Vector2(4.0 * s, 0.0)
		DoodleDraw.stroke(self, PackedVector2Array([hip, knee, foot, foot + Vector2(5.0 * s, 0.0)]), outline, 3.5 * s, false, 0.8, 520 + i)
	var torso: PackedVector2Array = PackedVector2Array([
		Vector2(-w, neck_y), Vector2(w, neck_y), Vector2(w - 1.0, hip_y), Vector2(-(w - 1.0), hip_y)])
	DoodleDraw.shape(self, torso, data.body_color, outline, 2.6, 1.0, 510)
	var head: Vector2 = Vector2(0.0, head_y)
	DoodleDraw.ellipse(self, head, Vector2(11.0, 11.0) * s, Color(1.0, 0.93, 0.80), outline, 2.6, 0.9, 511)
	draw_circle(head + Vector2(3.5, -2.0) * s, 1.8 * s, outline)
	draw_circle(head + Vector2(8.0, -2.0) * s, 1.8 * s, outline)
	DoodleDraw.line(self, head + Vector2(2.0, -6.0) * s, head + Vector2(9.5, -4.0) * s, outline, 2.0, 0.3, 512)
	DoodleDraw.line(self, head + Vector2(4.0, 5.0) * s, head + Vector2(8.0, 4.0) * s, outline, 1.8, 0.3, 513)
	_draw_accessories(head, neck_y, hip_y, s)


## Accesorios de la variante (sombreros, armaduras...). Se dibuja ya con el flip aplicado.
func _draw_accessories(_head: Vector2, _neck_y: float, _hip_y: float, _scale: float) -> void:
	pass


func _draw_weapon_arm() -> void:
	var weapon: WeaponData = data.weapon
	var s: float = data.body_scale
	var shoulder: Vector2 = Vector2(float(facing) * SHOULDER_OFFSET.x, SHOULDER_OFFSET.y) * s
	var angle: float = aim_direction.angle()
	var hand: Vector2 = shoulder + aim_direction * ARM_LENGTH * s
	DoodleDraw.line(self, shoulder, hand, DoodleDraw.OUTLINE_COLOR, 7.0 * s, 0.4, 530)
	DoodleDraw.line(self, shoulder, hand, data.body_color, 4.0 * s, 0.3, 531)
	DoodleShapes.draw_weapon(self, weapon.sprite_kind, weapon.sprite_size * s, hand, 7, angle, cos(angle) < 0.0)


## Aviso visual antes de atacar (marca "!"). Las variantes añaden su propio aviso.
func _draw_telegraph() -> void:
	var blink: bool = floori(telegraph_ratio * 8.0) % 2 == 0
	var color: Color = WARNING_COLOR if blink else Color(1.0, 0.6, 0.1)
	_draw_marker(marker_text, color)


func _draw_marker(text: String, color: Color) -> void:
	var top: float = -44.0 * data.body_scale - 16.0 if not data.flying else -26.0
	draw_string(ThemeDB.fallback_font, Vector2(-MARKER_WIDTH * 0.5, top), text,
			HORIZONTAL_ALIGNMENT_CENTER, MARKER_WIDTH, MARKER_FONT_SIZE, color)


func _draw_health_bar() -> void:
	if health == null or health.is_dead or health.current_health >= health.max_health:
		return
	var top: float = (-56.0 * data.body_scale if not data.flying else -body_size.y * 0.5) - HEALTH_BAR_GAP
	var rect: Rect2 = Rect2(-HEALTH_BAR_WIDTH * 0.5, top, HEALTH_BAR_WIDTH, HEALTH_BAR_HEIGHT)
	draw_rect(rect, Color(1.0, 1.0, 1.0, 0.85))
	draw_rect(Rect2(rect.position, Vector2(rect.size.x * health.get_ratio(), rect.size.y)), Color(0.85, 0.2, 0.2))
	draw_rect(rect, DoodleDraw.OUTLINE_COLOR, false, 1.2)
	if _marker_time > 0.0 and not is_telegraphing:
		_draw_marker("!", ALERT_COLOR)
