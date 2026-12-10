class_name WeaponHandler
extends Node
## Player weapons: an inventory of any number of weapons (the weapon wheel), each
## with its own ammo. Picking a weapon up only STORES it (or adds ammo if already
## owned); the player picks what to hold with next/previous: mouse wheel, Q, D-pad
## or a swipe on the wheel (touch). Fire modes: semi, auto, burst, explosive,
## continuous and thrown, plus ammo, reload, windup (minigun), spread and recoil.
## Projectiles are created by ProjectileSpawner (shared with enemies and vehicles).
## Powerups modify damage_multiplier, fire_rate_multiplier and infinite_ammo_active.

const FIRE_BUFFER_TIME: float = 0.12  # An early click is not lost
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
const ACTION_NEXT: StringName = &"weapon_next"
const ACTION_PREVIOUS: StringName = &"weapon_prev"

var player: Player
## Weapons carried, in wheel order (pickup order).
var inventory: Array[WeaponState] = []
var current_index: int = -1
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


func _ready() -> void:
	ensure_input_actions()


## Registers the wheel actions if project.godot does not define them
## (mouse wheel and D-pad). Safe to call many times.
static func ensure_input_actions() -> void:
	_ensure_action(ACTION_NEXT, MOUSE_BUTTON_WHEEL_DOWN, JOY_BUTTON_DPAD_RIGHT)
	_ensure_action(ACTION_PREVIOUS, MOUSE_BUTTON_WHEEL_UP, JOY_BUTTON_DPAD_LEFT)


static func _ensure_action(action: StringName, wheel: MouseButton, pad: JoyButton) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var wheel_event: InputEventMouseButton = InputEventMouseButton.new()
	wheel_event.button_index = wheel
	wheel_event.pressed = true
	InputMap.action_add_event(action, wheel_event)
	var pad_event: InputEventJoypadButton = InputEventJoypadButton.new()
	pad_event.button_index = pad
	pad_event.pressed = true
	InputMap.action_add_event(action, pad_event)


# --------------------------------------------------------------- Inventory
## The pistol (with limited ammo) + the starting weapon chosen in Customization.
func equip_loadout() -> void:
	var pistol: WeaponData = GameManager.get_weapon(&"beretta")
	if pistol != null:
		_store_weapon(pistol)
	var start_id: StringName = SaveSystem.get_starting_weapon()
	if start_id != &"beretta":
		var start_weapon: WeaponData = GameManager.get_weapon(start_id)
		if start_weapon != null:
			_store_weapon(start_weapon)
	_equip_best()


## Stores a weapon (or adds ammo if already owned). It does NOT equip it unless
## `auto_equip` is true or the player is holding nothing.
func give_weapon(data: WeaponData, auto_equip: bool = false) -> void:
	var index: int = _store_weapon(data)
	if current_index == -1 or auto_equip:
		equip_index(index)
	elif index == current_index:
		_emit_ammo()
	else:
		_emit_inventory()


func equip_index(index: int) -> void:
	if index < 0 or index >= inventory.size():
		return
	current_index = index
	_reload_left = 0.0
	_burst_left = 0
	_windup = 0.0
	_fire_buffer = 0.0
	var state: WeaponState = inventory[index]
	player.arm.set_weapon(state.data)
	AudioManager.play_sfx(&"click", -8.0)
	Events.weapon_changed.emit(state.data, index)
	_emit_inventory()
	_emit_ammo()


## Moves the wheel `step` positions (1 = next, -1 = previous).
func cycle_weapon(step: int = 1) -> void:
	if inventory.size() < 2:
		return
	equip_index(posmod(current_index + step, inventory.size()))


func current() -> WeaponState:
	if current_index < 0 or current_index >= inventory.size():
		return null
	return inventory[current_index]


func _store_weapon(data: WeaponData) -> int:
	var index: int = _index_of(data.id)
	if index != -1:
		inventory[index].add_ammo(data.magazine_size * 2)
		return index
	inventory.append(WeaponState.new(data))
	return inventory.size() - 1


func _index_of(weapon_id: StringName) -> int:
	for i: int in inventory.size():
		if inventory[i].data.id == weapon_id:
			return i
	return -1


func _equip_best() -> void:
	for slot: int in [WeaponData.Slot.PRIMARY, WeaponData.Slot.SECONDARY, WeaponData.Slot.THROWABLE]:
		for i: int in inventory.size():
			if int(inventory[i].data.slot) == slot:
				equip_index(i)
				return


func _remove_weapon(index: int) -> void:
	if index < 0 or index >= inventory.size():
		return
	var was_current: bool = index == current_index
	inventory.remove_at(index)
	if was_current:
		current_index = -1
		_equip_best()
		if current_index == -1:
			player.arm.set_weapon(null)
			_emit_inventory()
	else:
		if index < current_index:
			current_index -= 1
		_emit_inventory()


## Publishes the ammo again (powerups use it).
func refresh_ammo() -> void:
	_emit_ammo()
	_emit_inventory()


## Ammo pack: +1 magazine on every weapon with a reserve.
func give_ammo_pack() -> void:
	for state: WeaponState in inventory:
		if not state.is_infinite():
			state.add_ammo(maxi(state.data.magazine_size, 1))
	_emit_ammo()
	_emit_inventory()


func _emit_ammo() -> void:
	var state: WeaponState = current()
	if state == null:
		return
	Events.ammo_changed.emit(state.in_mag, state.reserve, state.is_infinite() or infinite_ammo_active)


func _emit_inventory() -> void:
	Events.weapon_inventory_changed.emit(inventory, current_index)


# ------------------------------------------------------------ Main loop
func _can_use_weapons() -> bool:
	return player != null and not player.is_dead and player.in_vehicle == null


func _unhandled_input(event: InputEvent) -> void:
	if not _can_use_weapons():
		return
	if event.is_action_pressed(ACTION_NEXT):
		cycle_weapon(1)
	elif event.is_action_pressed(ACTION_PREVIOUS):
		cycle_weapon(-1)


func _physics_process(delta: float) -> void:
	if not _can_use_weapons():
		return  # In a vehicle the vehicle fires
	_cooldown = maxf(0.0, _cooldown - delta)
	_throw_cooldown = maxf(0.0, _throw_cooldown - delta)
	var wants: bool = player.wants_to_fire()
	if wants and not _was_firing:
		_fire_buffer = FIRE_BUFFER_TIME
	else:
		_fire_buffer = maxf(0.0, _fire_buffer - delta)
	_was_firing = wants

	if Input.is_action_just_pressed("swap_weapon"):
		cycle_weapon(1)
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


# ------------------------------------------------------------------ Firing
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
	ProjectileSpawner.fire(parent, data, muzzle, direction, damage, true)
	# Recoil: push on the player + visual kick + screen shake on heavy weapons
	player.velocity.x -= direction.x * data.recoil
	player.arm.kick(minf(data.recoil * RECOIL_KICK_FACTOR, MAX_KICK), data.fire_mode != WeaponData.FireMode.CONTINUOUS)
	if data.recoil >= HEAVY_RECOIL:
		Events.camera_shake_requested.emit(data.recoil * HEAVY_SHAKE_FACTOR, HEAVY_SHAKE_TIME)
	AudioManager.play_sfx(data.sfx_id, -2.0, 1.0, PITCH_RANDOM)
	_emit_ammo()
	if state.in_mag <= 0 and not infinite_ammo_active and state.needs_reload():
		start_reload()


# ------------------------------------------------------------------ Thrown
## Throws the held throwable (or the first one carried) without switching weapons.
func _quick_throw() -> void:
	var state: WeaponState = _find_throwable()
	if state != null:
		_throw(state)


func _find_throwable() -> WeaponState:
	var held: WeaponState = current()
	if held != null and held.data.fire_mode == WeaponData.FireMode.THROWN:
		return held
	for state: WeaponState in inventory:
		if state.data.fire_mode == WeaponData.FireMode.THROWN:
			return state
	return null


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
	var thrown_damage: int = maxi(1, roundi(float(data.damage) * damage_multiplier))
	ProjectileSpawner.throw(parent, data, origin, launch, thrown_damage, true)
	player.arm.kick(THROW_KICK, false)
	AudioManager.play_sfx(data.sfx_id, -2.0, 1.0, PITCH_RANDOM)
	if state.total_ammo() <= 0:
		_remove_weapon(inventory.find(state))
	elif state == current():
		_emit_ammo()
	else:
		_emit_inventory()
	return true


# ------------------------------------------------------------------ Reload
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
	_emit_inventory()
