class_name TestArena
extends Node2D
## Test arena (Parts 3-4): platforms, low tunnel, spikes, a rack with all
## 13 weapons and practice dummies. Replaced by real levels in Part 7.
## ESC / Back button returns to the menu.

const GROUND_Y: float = 600.0
const WORLD_WIDTH: float = 5400.0
const GROUND_HEIGHT: float = 120.0
const WALL_THICKNESS: float = 60.0
const WALL_HEIGHT: float = 1400.0
const SPAWN_POINT: Vector2 = Vector2(160.0, GROUND_Y)
const CAMERA_OFFSET: Vector2 = Vector2(0.0, -80.0)
const CAMERA_SMOOTH_SPEED: float = 7.0
const CAMERA_LIMIT_TOP: int = -300
const PAPER_PARALLAX: float = 0.6
const RESPAWN_DELAY: float = 1.4
const SPIKE_DAMAGE: int = Balance.SPIKE_DAMAGE
const SPIKE_TICK: float = 0.5
const SPIKE_HEIGHT: float = 22.0
const RACK_START_X: float = 260.0
const RACK_STEP: float = 110.0
const SKIN_IDS: PackedStringArray = ["doodle_soldier", "sharp_agent", "pen_cowboy", "notebook_ninja"]
const RACK_WEAPONS: PackedStringArray = ["beretta", "uzi", "mp5", "ar15", "ak47", "fal", "scar_l",
		"m249", "minigun", "rocket_launcher", "flamethrower", "grenade", "molotov"]
const HELP_TEXT: String = "A/D move | SPACE/W jump | S crouch | SHIFT dash | Mouse aim and shoot (left click)\nE pick up weapon | Q swap weapon | R reload | G or right click throw grenade/molotov\n1-4 skins | 5 propulsion level | 8 dash stage | 9 jump level | 0 energy level (max = regen) | 6 jeep | 7 paper plane | E enter/exit vehicle | T respawn enemies | ESC menu\nPowerups: jump up to the badges above the rack\nEnemies at the far right (x > 3400): dodge their bullet patterns with the dash"
const ENEMY_SPAWNS: Array[Dictionary] = [
	{"id": &"thug", "x": 3450.0, "y": 600.0},
	{"id": &"shotgunner", "x": 3700.0, "y": 600.0},
	{"id": &"heavy", "x": 3950.0, "y": 600.0},
	{"id": &"grenadier", "x": 4250.0, "y": 600.0},
	{"id": &"sniper", "x": 4700.0, "y": 380.0},
	{"id": &"drone", "x": 4900.0, "y": 400.0},
	{"id": &"kamikaze", "x": 5050.0, "y": 600.0},
	{"id": &"kamikaze", "x": 5110.0, "y": 600.0},
	{"id": &"pyromaniac", "x": 5250.0, "y": 600.0},
]
const POWERUP_IDS: PackedStringArray = ["shield", "fire_rate", "damage", "speed_jump", "magnet",
		"infinite_ammo", "slow_time", "invincible", "infinite_energy", "double_shield"]
const POWERUP_START_X: float = 300.0
const POWERUP_STEP: float = 100.0
const POWERUP_HEIGHT: float = 95.0
const VEHICLE_SPAWN_OFFSET: Vector2 = Vector2(130.0, 0.0)
const NO_WEAPON_TEXT: String = "No weapon"
const INFINITE_TEXT: String = "INF"


# Spike drawing (inner class)
class SpikeDraw extends Node2D:
	var width: float = 100.0

	func _draw() -> void:
		var count: int = maxi(1, int(width / 20.0))
		var step: float = width / float(count)
		for i: int in count:
			var x: float = step * float(i)
			var tri: PackedVector2Array = PackedVector2Array([
				Vector2(x, 0.0), Vector2(x + step * 0.5, -SPIKE_HEIGHT), Vector2(x + step, 0.0)])
			DoodleDraw.shape(self, tri, Color(0.9, 0.35, 0.3), Color(0.35, 0.05, 0.05), 2.2, 0.8, 900 + i)


var player: Player
var camera: Camera2D

var _paper: PaperBackground
var _health_label: Label
var _weapon_label: Label
var _coin_label: Label
var _powerup_label: Label
var _vehicle_label: Label
var _powerup_lines: Dictionary = {}
var _coins: int = 0
var _weapon_name: String = NO_WEAPON_TEXT
var _ammo_text: String = ""
var _reload_text: String = ""
var _reload_token: int = 0
var _shake_strength: float = 0.0
var _shake_time: float = 0.0
var _shake_duration: float = 0.0


func _ready() -> void:
	_paper = PaperBackground.new()
	add_child(_paper)
	_build_level()
	_build_player()
	_build_hud()
	add_child(TouchControls.new())
	Events.player_died.connect(_on_player_died)
	Events.player_health_changed.connect(_on_health_changed)
	Events.weapon_changed.connect(_on_weapon_changed)
	Events.ammo_changed.connect(_on_ammo_changed)
	Events.reload_started.connect(_on_reload_started)
	Events.camera_shake_requested.connect(_on_camera_shake)
	Events.drop_requested.connect(_on_drop_requested)
	Events.coin_collected.connect(_on_coin_collected)
	Events.powerup_tick.connect(_on_powerup_tick)
	Events.powerup_ended.connect(_on_powerup_ended)
	Events.vehicle_entered.connect(_on_vehicle_entered)
	Events.vehicle_exited.connect(_on_vehicle_exited)
	Events.vehicle_health_changed.connect(_on_vehicle_health_changed)
	_on_health_changed(player.health.current_health, player.health.max_health)
	_refresh_weapon_label()


func _build_level() -> void:
	add_child(DoodlePlatform.create(Rect2(0.0, GROUND_Y, WORLD_WIDTH, GROUND_HEIGHT), Color(0.80, 0.88, 0.74)))
	add_child(DoodlePlatform.create(Rect2(-WALL_THICKNESS, GROUND_Y - WALL_HEIGHT + GROUND_HEIGHT, WALL_THICKNESS, WALL_HEIGHT), Color(0.85, 0.8, 0.7)))
	add_child(DoodlePlatform.create(Rect2(WORLD_WIDTH, GROUND_Y - WALL_HEIGHT + GROUND_HEIGHT, WALL_THICKNESS, WALL_HEIGHT), Color(0.85, 0.8, 0.7)))
	# Platform staircase (jumps and double jump)
	var steps: Array[Rect2] = [
		Rect2(1750.0, 490.0, 160.0, 24.0),
		Rect2(2000.0, 390.0, 160.0, 24.0),
		Rect2(2250.0, 290.0, 160.0, 24.0),
	]
	for rect: Rect2 in steps:
		add_child(DoodlePlatform.create(rect, Color(0.95, 0.85, 0.55)))
	# Low tunnel: only passable while crouching (40 px gap, crouched height is 32)
	add_child(DoodlePlatform.create(Rect2(2450.0, 470.0, 300.0, 90.0), Color(0.78, 0.75, 0.9)))
	_add_spikes(Vector2(2800.0, GROUND_Y), 120.0)
	add_child(DoodlePlatform.create(Rect2(4600.0, 380.0, 220.0, 24.0), Color(0.95, 0.85, 0.55)))
	_build_weapon_rack()
	_build_powerups()
	_build_dummies()
	_build_enemies()
	_build_vehicles()


func _build_weapon_rack() -> void:
	for i: int in RACK_WEAPONS.size():
		var x: float = RACK_START_X + RACK_STEP * float(i)
		add_child(WeaponPickup.create(StringName(RACK_WEAPONS[i]), Vector2(x, GROUND_Y), false, false))


func _build_dummies() -> void:
	var plain: Color = Color(0.95, 0.85, 0.6)
	add_child(TestDummy.create(Vector2(1650.0, GROUND_Y), "Dummy", 1.0, 1.0, 1.0, plain))
	add_child(TestDummy.create(Vector2(2330.0, 290.0), "Elevated dummy", 1.0, 1.0, 1.0, plain))
	add_child(TestDummy.create(Vector2(3000.0, GROUND_Y), "Armored (bullets x0.4, explosion x1.6)", 0.4, 1.6, 1.0, Color(0.6, 0.65, 0.72)))
	add_child(TestDummy.create(Vector2(3120.0, GROUND_Y), "Fireproof (fire x0.1)", 1.0, 1.0, 0.1, Color(0.6, 0.78, 0.95)))
	add_child(TestDummy.create(Vector2(3240.0, GROUND_Y), "Dummy", 1.0, 1.0, 1.0, plain))


func _build_powerups() -> void:
	for i: int in POWERUP_IDS.size():
		var x: float = POWERUP_START_X + POWERUP_STEP * float(i)
		add_child(PowerupPickup.create(StringName(POWERUP_IDS[i]), Vector2(x, GROUND_Y - POWERUP_HEIGHT)))


func _build_vehicles() -> void:
	_spawn_vehicle(&"jeep", Vector2(2150.0, GROUND_Y))
	_spawn_vehicle(&"paper_plane", Vector2(3340.0, 520.0))


func _spawn_vehicle(id: StringName, world_position: Vector2) -> void:
	var vehicle: BaseVehicle = VehicleFactory.create(id)
	if vehicle != null:
		vehicle.position = world_position
		add_child(vehicle)


func _build_enemies() -> void:
	for spawn: Dictionary in ENEMY_SPAWNS:
		var enemy: BaseEnemy = EnemyFactory.create(StringName(spawn["id"]))
		if enemy != null:
			enemy.position = Vector2(float(spawn["x"]), float(spawn["y"]))
			add_child(enemy)


func _respawn_enemies() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		node.queue_free()
	_build_enemies.call_deferred()


func _add_spikes(base: Vector2, width: float) -> void:
	var hitbox: HitboxComponent = HitboxComponent.new()
	hitbox.damage = SPIKE_DAMAGE
	hitbox.source_kind = DamageSource.OBSTACLE
	hitbox.tick_interval = SPIKE_TICK
	hitbox.collision_layer = 0
	hitbox.collision_mask = Layers.PLAYER
	hitbox.position = base
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(width, SPIKE_HEIGHT)
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = shape
	collider.position = Vector2(width * 0.5, -SPIKE_HEIGHT * 0.5)
	hitbox.add_child(collider)
	add_child(hitbox)
	var spikes: SpikeDraw = SpikeDraw.new()
	spikes.width = width
	spikes.position = base
	spikes.material = DoodleDraw.make_boil_material()
	add_child(spikes)


func _build_player() -> void:
	player = Player.new()
	player.position = SPAWN_POINT
	add_child(player)
	camera = Camera2D.new()
	camera.position = CAMERA_OFFSET
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = CAMERA_SMOOTH_SPEED
	camera.limit_left = 0
	camera.limit_right = int(WORLD_WIDTH)
	camera.limit_top = CAMERA_LIMIT_TOP
	camera.limit_bottom = int(GROUND_Y + GROUND_HEIGHT)
	player.add_child(camera)


func _build_hud() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	add_child(layer)
	var help: Label = Label.new()
	help.text = HELP_TEXT
	help.position = Vector2(16.0, 10.0)
	help.add_theme_font_size_override("font_size", 16)
	help.add_theme_color_override("font_color", Color(0.1, 0.12, 0.3))
	layer.add_child(help)
	_health_label = Label.new()
	_health_label.position = Vector2(16.0, 84.0)
	_health_label.add_theme_font_size_override("font_size", 26)
	_health_label.add_theme_color_override("font_color", Color(0.75, 0.1, 0.15))
	layer.add_child(_health_label)
	_weapon_label = Label.new()
	_weapon_label.position = Vector2(16.0, 118.0)
	_weapon_label.add_theme_font_size_override("font_size", 26)
	_weapon_label.add_theme_color_override("font_color", Color(0.1, 0.3, 0.15))
	layer.add_child(_weapon_label)
	_coin_label = Label.new()
	_coin_label.position = Vector2(16.0, 152.0)
	_coin_label.add_theme_font_size_override("font_size", 22)
	_coin_label.add_theme_color_override("font_color", Color(0.55, 0.38, 0.05))
	_coin_label.text = "Coins: 0"
	layer.add_child(_coin_label)
	_powerup_label = Label.new()
	_powerup_label.position = Vector2(16.0, 184.0)
	_powerup_label.add_theme_font_size_override("font_size", 18)
	_powerup_label.add_theme_color_override("font_color", Color(0.3, 0.1, 0.5))
	layer.add_child(_powerup_label)
	_vehicle_label = Label.new()
	_vehicle_label.position = Vector2(16.0, 340.0)
	_vehicle_label.add_theme_font_size_override("font_size", 22)
	_vehicle_label.add_theme_color_override("font_color", Color(0.1, 0.25, 0.5))
	layer.add_child(_vehicle_label)


func _process(delta: float) -> void:
	var view: Vector2 = get_viewport_rect().size
	_paper.set_scroll((camera.get_screen_center_position() - view * 0.5) * PAPER_PARALLAX)
	if _shake_time > 0.0:
		_shake_time -= delta
		var ratio: float = clampf(_shake_time / maxf(_shake_duration, 0.001), 0.0, 1.0)
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _shake_strength * ratio
	else:
		camera.offset = Vector2.ZERO


func _on_camera_shake(strength: float, duration: float) -> void:
	if not bool(SaveSystem.get_setting("screen_shake", true)):
		return
	if strength >= _shake_strength * clampf(_shake_time / maxf(_shake_duration, 0.001), 0.0, 1.0):
		_shake_strength = strength
		_shake_duration = duration
		_shake_time = duration


# Coins are created deferred: the drop happens inside physics callbacks
func _on_drop_requested(item_id: StringName, world_position: Vector2) -> void:
	var item: Node2D = ItemSpawner.create(item_id, world_position)
	if item != null:
		add_child.call_deferred(item)


func _on_powerup_tick(id: StringName, remaining: float, _duration: float) -> void:
	var data: PowerupData = GameManager.get_powerup(id)
	if data != null:
		_powerup_lines[id] = "%s  %.1fs" % [data.display_name, remaining]
		_refresh_powerups()


func _on_powerup_ended(data: PowerupData) -> void:
	_powerup_lines.erase(data.id)
	_refresh_powerups()


func _refresh_powerups() -> void:
	var lines: PackedStringArray = []
	for key: Variant in _powerup_lines:
		lines.append(str(_powerup_lines[key]))
	_powerup_label.text = "\n".join(lines)


func _on_vehicle_entered(vehicle_name: String) -> void:
	_vehicle_label.text = "IN VEHICLE: %s  (E to exit)" % vehicle_name


func _on_vehicle_exited() -> void:
	_vehicle_label.text = ""


func _on_vehicle_health_changed(current: int, maximum: int) -> void:
	if _vehicle_label.text != "":
		_vehicle_label.text = "VEHICLE  health %d / %d  (E to exit)" % [current, maximum]


func _on_coin_collected(amount: int) -> void:
	_coins += amount
	_coin_label.text = "Coins: %d" % _coins


func _on_health_changed(current: int, maximum: int) -> void:
	_health_label.text = "HEALTH: %d / %d   |   Jump L%d  Propulsion L%d  Dash S%d  Energy L%d" % [current, maximum,
			player.stats.jump_level, player.stats.propulsion_level, player.stats.dash_stage, player.stats.energy_level]


func _refresh_health_label() -> void:
	_on_health_changed(player.health.current_health, player.health.max_health)


func _on_weapon_changed(weapon: WeaponData, _slot: int) -> void:
	_weapon_name = weapon.display_name
	_reload_text = ""
	_reload_token += 1
	_refresh_weapon_label()


func _on_ammo_changed(in_mag: int, reserve: int, infinite: bool) -> void:
	_ammo_text = "%d / %s" % [in_mag, INFINITE_TEXT if infinite else str(reserve)]
	_refresh_weapon_label()


func _on_reload_started(duration: float) -> void:
	_reload_token += 1
	var token: int = _reload_token
	_reload_text = "  (reloading...)"
	_refresh_weapon_label()
	get_tree().create_timer(duration).timeout.connect(func() -> void:
		if token == _reload_token:
			_reload_text = ""
			_refresh_weapon_label())


func _refresh_weapon_label() -> void:
	_weapon_label.text = "%s   %s%s" % [_weapon_name, _ammo_text, _reload_text]


func _on_player_died() -> void:
	get_tree().create_timer(RESPAWN_DELAY).timeout.connect(_respawn)


func _respawn() -> void:
	if is_instance_valid(player):
		player.revive(SPAWN_POINT)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Events.screen_requested.emit(&"main_menu", {})
		return
	var key_event: InputEventKey = event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	var index: int = key_event.keycode - KEY_1
	if index >= 0 and index < SKIN_IDS.size():
		var skin: SkinData = GameManager.get_skin(StringName(SKIN_IDS[index]))
		if skin != null:
			player.apply_skin(skin)
	elif key_event.keycode == KEY_5:
		player.stats.propulsion_level = (player.stats.propulsion_level + 1) % (Balance.PROPULSION_MAX_LEVEL + 1)
		_refresh_health_label()
	elif key_event.keycode == KEY_8:
		player.stats.dash_stage = (player.stats.dash_stage + 1) % Balance.DASH_DURATION.size()
		_refresh_health_label()
	elif key_event.keycode == KEY_9:
		player.stats.jump_level = (player.stats.jump_level + 1) % (Balance.JUMP_MAX_LEVEL + 1)
		_refresh_health_label()
	elif key_event.keycode == KEY_0:
		player.stats.energy_level = (player.stats.energy_level + 1) % (Balance.ENERGY_MAX_LEVEL + 1)
		_refresh_health_label()
	elif key_event.keycode == KEY_T:
		_respawn_enemies()
	elif key_event.keycode == KEY_6:
		_spawn_vehicle(&"jeep", player.global_position + VEHICLE_SPAWN_OFFSET)
	elif key_event.keycode == KEY_7:
		_spawn_vehicle(&"paper_plane", player.global_position + VEHICLE_SPAWN_OFFSET + Vector2(0.0, -70.0))
