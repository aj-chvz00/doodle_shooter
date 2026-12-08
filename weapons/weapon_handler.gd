class_name WeaponHandler
extends Node
## Gestiona las armas del jugador: 3 slots (primaria, secundaria, arrojadiza),
## disparo según el modo del WeaponData (semi, auto, ráfaga, explosivo, continuo,
## arrojadizo), munición, recarga, giro previo (minigun), dispersión y retroceso.
## Los powerups (Parte 6) modifican damage_multiplier, fire_rate_multiplier e
## infinite_ammo_active.

const SLOT_COUNT: int = 3
const FIRE_BUFFER_TIME: float = 0.12  # Un clic adelantado no se pierde
const DRY_FIRE_COOLDOWN: float = 0.25
const WINDUP_DECAY_FACTOR: float = 1.5
const RECOIL_KICK_FACTOR: float = 0.12
const MAX_KICK: float = 10.0
const HEAVY_RECOIL: float = 60.0
const HEAVY_SHAKE_FACTOR: float = 0.04
const HEAVY_SHAKE_TIME: float = 0.1
const PITCH_RANDOM: float = 0.05
const THROW_UPWARD_BIAS: float = -140.0
const THROW_INHERIT_VELOCITY: float = 0.5
const THROW_SPAWN_DISTANCE: float = 18.0
const THROW_KICK: float = 4.0

var player: Player
var slots: Array[WeaponState] = []
var current_slot: int = -1
var damage_multiplier: float = 1.0
var fire_rate_multiplier: float = 1.0
var infinite_ammo_active: bool = false

var _cooldown: float = 0.0
var _throw_cooldown: float = 0.0
var _reload_left: float = 0.0
var _windup: float = 0.0
var _fire_buffer: float = 0.0
var _was_firing: bool = false
var _burst_left: int = 0
var _burst_timer: float = 0.0


func _init() -> void:
	slots.resize(SLOT_COUNT)


# --------------------------------------------------------------- Equipo
## Beretta siempre + arma inicial elegida en Personalización.
func equip_loadout() -> void:
	var beretta: WeaponData = GameManager.get_weapon(&"beretta")
	if beretta != null:
		give_weapon(beretta, false)
	var start_id: StringName = SaveSystem.get_starting_weapon()
	if start_id != &"beretta":
		var start_weapon: WeaponData = GameManager.get_weapon(start_id)
		if start_weapon != null:
			give_weapon(start_weapon, false)
	_equip_best()


## Añade un arma a su slot (o munición si ya la tiene). Equipa si auto_equip.
func give_weapon(data: WeaponData, auto_equip: bool = true) -> void:
	var index: int = int(data.slot)
	var existing: WeaponState = slots[index]
	if existing != null and existing.data.id == data.id:
		existing.add_ammo(data.magazine_size * 2)
		if index == current_slot:
			_emit_ammo()
		return
	slots[index] = WeaponState.new(data)
	if auto_equip or current_slot == -1:
		equip_slot(index)


func equip_slot(index: int) -> void:
	if index < 0 or index >= SLOT_COUNT or slots[index] == null:
		return
	current_slot = index
	_reload_left = 0.0
	_burst_left = 0
	_windup = 0.0
	_fire_buffer = 0.0
	var state: WeaponState = slots[index]
	player.arm.set_weapon(state.data)
	AudioManager.play_sfx(&"click", -8.0)
	Events.weapon_changed.emit(state.data, index)
	_emit_ammo()


func cycle_weapon() -> void:
	for step: int in range(1, SLOT_COUNT + 1):
		var index: int = (current_slot + step) % SLOT_COUNT
		if slots[index] != null:
			equip_slot(index)
			return


func current() -> WeaponState:
	if current_slot < 0:
		return null
	return slots[current_slot]


func _equip_best() -> void:
	for index: int in [WeaponData.Slot.PRIMARY, WeaponData.Slot.SECONDARY, WeaponData.Slot.THROWABLE]:
		if slots[index] != null:
			equip_slot(index)
			return


func _remove_slot(index: int) -> void:
	slots[index] = null
	if index == current_slot:
		current_slot = -1
		_equip_best()


## Vuelve a publicar la munición (los powerups lo usan).
func refresh_ammo() -> void:
	_emit_ammo()


## Paquete de munición: +1 cargador en cada arma con reserva.
func give_ammo_pack() -> void:
	for state: WeaponState in slots:
		if state != null and not state.is_infinite():
			state.add_ammo(maxi(state.data.magazine_size, 1))
	_emit_ammo()


func _emit_ammo() -> void:
	var state: WeaponState = current()
	if state == null:
		return
	Events.ammo_changed.emit(state.in_mag, state.reserve, state.is_infinite() or infinite_ammo_active)


# ------------------------------------------------------------ Bucle principal
func _physics_process(delta: float) -> void:
	if player == null or player.is_dead or player.in_vehicle != null:
		return  # En un vehículo dispara el vehículo
	_cooldown = maxf(0.0, _cooldown - delta)
	_throw_cooldown = maxf(0.0, _throw_cooldown - delta)
	var wants: bool = player.wants_to_fire()
	if wants and not _was_firing:
		_fire_buffer = FIRE_BUFFER_TIME
	else:
		_fire_buffer = maxf(0.0, _fire_buffer - delta)
	_was_firing = wants

	if Input.is_action_just_pressed("swap_weapon"):
		cycle_weapon()
	if Input.is_action_just_pressed("throw"):
		_quick_throw()
	if Input.is_action_just_pressed("reload"):
		start_reload()

	var state: WeaponState = current()
	if state == null:
		player.weapon_speed_multiplier = 1.0
		return
	_update_windup(delta, state, wants)
	_update_reload(delta, state)
	_update_burst(delta, state)
	if _reload_left > 0.0 or _burst_left > 0.0:
		return
	match state.data.fire_mode:
		WeaponData.FireMode.SEMI, WeaponData.FireMode.EXPLOSIVE, WeaponData.FireMode.THROWN:
			if _fire_buffer > 0.0 and _try_fire(state):
				_fire_buffer = 0.0
		WeaponData.FireMode.AUTO, WeaponData.FireMode.CONTINUOUS:
			if wants:
				_try_fire(state)
		WeaponData.FireMode.BURST:
			if _fire_buffer > 0.0 and _try_burst(state):
				_fire_buffer = 0.0


func _update_windup(delta: float, state: WeaponState, wants: bool) -> void:
	var data: WeaponData = state.data
	if data.windup_time <= 0.0:
		_windup = 0.0
		player.weapon_speed_multiplier = data.move_speed_multiplier if wants else 1.0
		return
	var spinning: bool = wants and _reload_left <= 0.0
	var change: float = delta if spinning else -delta * WINDUP_DECAY_FACTOR
	_windup = clampf(_windup + change, 0.0, data.windup_time)
	player.weapon_speed_multiplier = data.move_speed_multiplier if (wants or _windup > 0.0) else 1.0


# ------------------------------------------------------------------ Disparo
func _try_fire(state: WeaponState) -> bool:
	var data: WeaponData = state.data
	if data.fire_mode == WeaponData.FireMode.THROWN:
		return _throw(state)
	if _cooldown > 0.0:
		return false
	if data.windup_time > 0.0 and _windup < data.windup_time:
		return false
	if state.in_mag <= 0 and not infinite_ammo_active:
		if state.needs_reload():
			start_reload()
		else:
			_cooldown = DRY_FIRE_COOLDOWN
			AudioManager.play_sfx(&"click")
		return false
	_fire_once(state)
	return true


func _try_burst(state: WeaponState) -> bool:
	if _cooldown > 0.0 or (state.in_mag <= 0 and not infinite_ammo_active):
		if state.in_mag <= 0 and state.needs_reload():
			start_reload()
		return false
	_burst_left = state.data.burst_count
	_burst_timer = 0.0
	return true


func _update_burst(delta: float, state: WeaponState) -> void:
	if _burst_left <= 0:
		return
	_burst_timer -= delta
	if _burst_timer > 0.0:
		return
	if state.in_mag <= 0 and not infinite_ammo_active:
		_burst_left = 0
		return
	_fire_once(state)
	_burst_left -= 1
	_burst_timer = state.data.burst_interval
	if _burst_left <= 0:
		_cooldown = state.data.shot_interval() / maxf(fire_rate_multiplier, 0.1)


func _fire_once(state: WeaponState) -> void:
	var data: WeaponData = state.data
	var parent: Node = player.get_parent()
	if parent == null:
		return
	if not infinite_ammo_active:
		state.in_mag -= 1
	_cooldown = data.shot_interval() / maxf(fire_rate_multiplier, 0.1)
	var direction: Vector2 = player.aim_direction
	var muzzle: Vector2 = player.arm.get_muzzle_global()
	var damage: int = maxi(1, roundi(float(data.damage) * damage_multiplier))
	for i: int in maxi(data.pellets, 1):
		var angle: float = direction.angle() + deg_to_rad(data.spread_degrees) * randf_range(-0.5, 0.5)
		_spawn_projectile(parent, data, muzzle, Vector2.from_angle(angle), damage)
	# Retroceso: empuje al jugador + patada visual + sacudida en armas pesadas
	player.velocity.x -= direction.x * data.recoil
	player.arm.kick(minf(data.recoil * RECOIL_KICK_FACTOR, MAX_KICK), data.fire_mode != WeaponData.FireMode.CONTINUOUS)
	if data.recoil >= HEAVY_RECOIL:
		Events.camera_shake_requested.emit(data.recoil * HEAVY_SHAKE_FACTOR, HEAVY_SHAKE_TIME)
	AudioManager.play_sfx(data.sfx_id, -2.0, 1.0, PITCH_RANDOM)
	_emit_ammo()
	if state.in_mag <= 0 and not infinite_ammo_active and state.needs_reload():
		start_reload()


func _spawn_projectile(parent: Node, data: WeaponData, pos: Vector2, direction: Vector2, damage: int) -> void:
	match data.projectile_kind:
		WeaponData.PROJ_ROCKET:
			var rocket: Rocket = Rocket.new()
			rocket.setup(data, direction, damage, true)
			parent.add_child(rocket)
			rocket.global_position = pos
		WeaponData.PROJ_FLAME:
			var flame: FlameShot = FlameShot.new()
			flame.setup(data, direction, damage, true)
			parent.add_child(flame)
			flame.global_position = pos
		_:
			var bullet: Bullet = Bullet.new()
			bullet.setup(data, direction, damage, true)
			parent.add_child(bullet)
			bullet.global_position = pos


# ------------------------------------------------------------------ Arrojadizas
## Lanza el arma del slot arrojadizo sin cambiar de arma (acción "throw").
func _quick_throw() -> void:
	var state: WeaponState = slots[WeaponData.Slot.THROWABLE]
	if state != null:
		_throw(state)


func _throw(state: WeaponState) -> bool:
	if _throw_cooldown > 0.0 or state.total_ammo() <= 0:
		return false
	var data: WeaponData = state.data
	var parent: Node = player.get_parent()
	if parent == null:
		return false
	if not infinite_ammo_active:
		state.in_mag -= 1
		if state.in_mag <= 0 and state.reserve > 0:
			state.in_mag = 1
			state.reserve -= 1
	_throw_cooldown = data.shot_interval()
	var origin: Vector2 = player.arm.global_position + player.aim_direction * THROW_SPAWN_DISTANCE
	var launch: Vector2 = player.aim_direction * data.bullet_speed \
			+ Vector2(player.velocity.x * THROW_INHERIT_VELOCITY, THROW_UPWARD_BIAS)
	var thrown: ThrownProjectile = ThrownProjectile.new()
	thrown.setup(data, launch, maxi(1, roundi(float(data.damage) * damage_multiplier)), true)
	parent.add_child(thrown)
	thrown.global_position = origin
	player.arm.kick(THROW_KICK, false)
	AudioManager.play_sfx(data.sfx_id, -2.0, 1.0, PITCH_RANDOM)
	if state.total_ammo() <= 0:
		_remove_slot(int(data.slot))
	elif int(data.slot) == current_slot:
		_emit_ammo()
	return true


# ------------------------------------------------------------------ Recarga
func start_reload() -> void:
	var state: WeaponState = current()
	if state == null or _reload_left > 0.0 or not state.needs_reload():
		return
	if state.data.fire_mode == WeaponData.FireMode.THROWN:
		return
	_reload_left = state.data.reload_time
	_burst_left = 0
	Events.reload_started.emit(_reload_left)
	AudioManager.play_sfx(&"reload")


func _update_reload(delta: float, state: WeaponState) -> void:
	if _reload_left <= 0.0:
		return
	_reload_left -= delta
	if _reload_left > 0.0:
		return
	_reload_left = 0.0
	var needed: int = state.data.magazine_size - state.in_mag
	if state.is_infinite() or infinite_ammo_active:
		state.in_mag += needed
	else:
		var taken: int = mini(needed, state.reserve)
		state.in_mag += taken
		state.reserve -= taken
	_emit_ammo()
