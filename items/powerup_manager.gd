class_name PowerupManager
extends Node
## Player's temporary powerups. Different types stack; picking up one that is already
## active resets its duration. Times are measured in REAL time (the slow time
## powerup does not stretch its own duration). Emits powerup_started/tick/ended.

const TICK_INTERVAL: float = 0.1
const MIN_TIME_SCALE: float = 0.05
const SPEED_JUMP_RATIO: float = 0.6
const INVINCIBLE_HUE_SPEED: float = 2.0
const INVINCIBLE_SATURATION: float = 0.45

var player: Player

var _active: Dictionary = {}  # id -> {"data": PowerupData, "remaining": float}
var _tick_timer: float = 0.0
var _rainbow_time: float = 0.0


func _ready() -> void:
	player.hurtbox.absorbed.connect(_on_shield_absorbed)
	Events.player_died.connect(clear_all)


func _exit_tree() -> void:
	# Safety: do not leave the game in slow motion or with the magnet on if the player disappears
	for key: Variant in _active:
		_disable((_active[key] as Dictionary)["data"] as PowerupData)


func apply(data: PowerupData) -> void:
	_active[data.id] = {"data": data, "remaining": data.duration}
	_enable(data)  # Idempotent: picking it up again refreshes values and duration
	Events.powerup_started.emit(data, data.duration)
	AudioManager.play_sfx(&"powerup")


func is_active(id: StringName) -> bool:
	return _active.has(id)


func clear_all() -> void:
	var ids: Array = _active.keys()
	for id: Variant in ids:
		_expire(StringName(id))


func _process(delta: float) -> void:
	if _active.is_empty():
		return
	var real_delta: float = delta / maxf(Engine.time_scale, MIN_TIME_SCALE)
	_tick_timer -= real_delta
	var emit_tick: bool = _tick_timer <= 0.0
	if emit_tick:
		_tick_timer = TICK_INTERVAL
	var expired: Array[StringName] = []
	for key: Variant in _active:
		var entry: Dictionary = _active[key]
		var remaining: float = float(entry["remaining"]) - real_delta
		entry["remaining"] = remaining
		var data: PowerupData = entry["data"] as PowerupData
		if emit_tick:
			Events.powerup_tick.emit(data.id, maxf(remaining, 0.0), data.duration)
		if remaining <= 0.0:
			expired.append(data.id)
	for id: StringName in expired:
		_expire(id)
	if player.invincible:
		_rainbow_time += real_delta
		var hue: float = fmod(_rainbow_time * INVINCIBLE_HUE_SPEED, 1.0)
		player.rig.modulate = Color.from_hsv(hue, INVINCIBLE_SATURATION, 1.0, player.rig.modulate.a)


func _expire(id: StringName) -> void:
	if not _active.has(id):
		return
	var data: PowerupData = (_active[id] as Dictionary)["data"] as PowerupData
	_active.erase(id)
	_disable(data)
	Events.powerup_ended.emit(data)


func _on_shield_absorbed(remaining_hits: int) -> void:
	if remaining_hits > 0:
		return
	for key: Variant in _active.keys():
		var data: PowerupData = (_active[key] as Dictionary)["data"] as PowerupData
		if data.effect == PowerupData.Effect.SHIELD:
			_expire(data.id)


func _enable(data: PowerupData) -> void:
	match data.effect:
		PowerupData.Effect.SHIELD:
			player.hurtbox.shield_hits = int(data.value)
		PowerupData.Effect.FIRE_RATE:
			player.weapons.fire_rate_multiplier = data.value
		PowerupData.Effect.DAMAGE:
			player.weapons.damage_multiplier = data.value
		PowerupData.Effect.SPEED_JUMP:
			player.external_speed_multiplier = data.value
			player.jump_multiplier = 1.0 + (data.value - 1.0) * SPEED_JUMP_RATIO
		PowerupData.Effect.MAGNET:
			Coin.magnet_range = data.value
		PowerupData.Effect.INFINITE_AMMO:
			player.weapons.infinite_ammo_active = true
			player.weapons.refresh_ammo()
		PowerupData.Effect.SLOW_TIME:
			Events.time_scale_requested.emit(data.value)
		PowerupData.Effect.INVINCIBLE:
			player.invincible = true
		PowerupData.Effect.DOUBLE_JUMP:
			player.double_jump_enabled = true


func _disable(data: PowerupData) -> void:
	match data.effect:
		PowerupData.Effect.SHIELD:
			player.hurtbox.shield_hits = 0
		PowerupData.Effect.FIRE_RATE:
			player.weapons.fire_rate_multiplier = 1.0
		PowerupData.Effect.DAMAGE:
			player.weapons.damage_multiplier = 1.0
		PowerupData.Effect.SPEED_JUMP:
			player.external_speed_multiplier = 1.0
			player.jump_multiplier = 1.0
		PowerupData.Effect.MAGNET:
			Coin.magnet_range = 0.0
		PowerupData.Effect.INFINITE_AMMO:
			player.weapons.infinite_ammo_active = false
			player.weapons.refresh_ammo()
		PowerupData.Effect.SLOW_TIME:
			Events.time_scale_requested.emit(1.0)
		PowerupData.Effect.INVINCIBLE:
			player.invincible = false
			player.rig.modulate = Color(1.0, 1.0, 1.0, player.rig.modulate.a)
		PowerupData.Effect.DOUBLE_JUMP:
			player.double_jump_enabled = false
