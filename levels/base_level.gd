class_name BaseLevel
extends Node2D
## Base side-scrolling level. Builds: paper background with parallax, limits,
## player, camera (CameraRig), HUD, goal and progress. There are no checkpoints:
## after losing a life the player reappears a few meters back on safe ground. Concrete
## levels extend this class and override _build_level() using the add_*
## helpers. GameManager stores the stats; this node only assembles the world.

const GROUND_Y: float = 600.0
const GROUND_HEIGHT: float = 140.0
const WALL_THICKNESS: float = 60.0
const WALL_HEIGHT: float = 1800.0
const SPAWN_X: float = 160.0
const CAMERA_LIMIT_TOP: float = -500.0
const CAMERA_LIMIT_BOTTOM: float = GROUND_Y + 220.0
const PIT_KILL_DEPTH: float = 520.0
const FALL_IFRAMES: float = 1.5
const PAPER_PARALLAX: float = 0.6
const PROGRESS_INTERVAL: float = 0.1
const CULL_INTERVAL: float = 0.25
const ENEMY_ACTIVATION_DISTANCE: float = 1700.0
const GROUND_COLOR: Color = Color(0.80, 0.88, 0.74)
const PLATFORM_COLOR: Color = Color(0.95, 0.85, 0.55)
const BLOCK_COLOR: Color = Color(0.82, 0.74, 0.66)
const COIN_HEIGHT: float = 40.0
const SAFE_PROBE_UP: float = 8.0
const SAFE_PROBE_DOWN: float = 40.0

var chapter: ChapterData
var level_data: LevelData
var player: Player
var camera: CameraRig
var hud: LevelHud
## Where the player starts the level.
var spawn_point: Vector2 = Vector2(SPAWN_X, GROUND_Y)
var goal_x: float = 0.0

var _paper: PaperBackground
var _parallax_layers: Array[DoodleParallax] = []
var _safe_spots: Array[Vector2] = []
var _progress_timer: float = 0.0
var _cull_timer: float = 0.0


func setup(chapter_data: ChapterData, level: LevelData) -> void:
	chapter = chapter_data
	level_data = level


func _ready() -> void:
	if level_data == null:
		push_error("BaseLevel without LevelData")
		return
	_paper = PaperBackground.new()
	add_child(_paper)
	_build_boundaries()
	hud = LevelHud.new()  # Before the player so it receives its initial signals
	add_child(hud)
	add_child(TouchControls.new())
	_build_level()
	_build_player()
	_build_parallax()
	Events.drop_requested.connect(_on_drop_requested)
	Events.player_respawn_requested.connect(respawn_player)
	AudioManager.play_music(level_data.music_id)
	hud.show_intro(level_data)


# ------------------------------------------------------------ Virtuals
## Builds the level content (ground, enemies, items...). Required.
func _build_level() -> void:
	push_warning("BaseLevel._build_level() not implemented in %s" % level_data.id)


## Background parallax style: &"alley" or &"highway".
func _parallax_style() -> StringName:
	return &"alley"


# ------------------------------------------------------------ Construction
func _build_boundaries() -> void:
	var length: float = level_data.length_px
	add_child(DoodlePlatform.create(Rect2(-WALL_THICKNESS, GROUND_Y - WALL_HEIGHT + GROUND_HEIGHT, WALL_THICKNESS, WALL_HEIGHT), BLOCK_COLOR))
	add_child(DoodlePlatform.create(Rect2(length, GROUND_Y - WALL_HEIGHT + GROUND_HEIGHT, WALL_THICKNESS, WALL_HEIGHT), BLOCK_COLOR))


func _build_player() -> void:
	player = Player.new()
	player.position = spawn_point
	add_child(player)
	_safe_spots = [spawn_point]
	camera = CameraRig.new()
	camera.set_world_limits(0.0, level_data.length_px, CAMERA_LIMIT_TOP, CAMERA_LIMIT_BOTTOM)
	player.add_child(camera)


func _build_parallax() -> void:
	var style: StringName = _parallax_style()
	var far: DoodleParallax = _make_parallax(0.25, style, Color(0.76, 0.82, 0.92), 11)
	var near: DoodleParallax = _make_parallax(0.5, style, Color(0.66, 0.72, 0.84), 22)
	# Parallax layers go behind everything else
	far.z_index = -20
	near.z_index = -10
	add_child(far)
	add_child(near)
	_parallax_layers = [far, near]


func _make_parallax(scale: float, style: StringName, color: Color, seed_value: int) -> DoodleParallax:
	var layer: DoodleParallax = DoodleParallax.new()
	layer.scroll_scale = scale
	layer.style = style if scale > 0.4 else &"alley"
	layer.tint = color
	layer.span = level_data.length_px * scale + 2200.0
	layer.base_y = GROUND_Y
	layer.seed_value = seed_value
	layer.follow = camera
	return layer


# ------------------------------------------------------------ add_* helpers
func add_ground(from_x: float, to_x: float, color: Color = GROUND_COLOR) -> void:
	add_child(DoodlePlatform.create(Rect2(from_x, GROUND_Y, to_x - from_x, GROUND_HEIGHT), color))


func add_block(rect: Rect2, color: Color = BLOCK_COLOR) -> void:
	add_child(DoodlePlatform.create(rect, color))


## Floating platform (y = height of its surface).
func add_platform(x: float, y: float, width: float, height: float = 24.0) -> void:
	add_child(DoodlePlatform.create(Rect2(x, y, width, height), PLATFORM_COLOR))


func add_enemy(id: StringName, x: float, y: float = GROUND_Y) -> BaseEnemy:
	var enemy: BaseEnemy = EnemyFactory.create(id)
	if enemy != null:
		enemy.position = Vector2(x, y)
		add_child(enemy)
	return enemy


func add_weapon(id: StringName, x: float, y: float = GROUND_Y, auto_pickup: bool = true) -> void:
	add_child(WeaponPickup.create(id, Vector2(x, y), auto_pickup, true))


func add_powerup(id: StringName, x: float, y: float = GROUND_Y - 60.0) -> void:
	add_child(PowerupPickup.create(id, Vector2(x, y)))


## Loose item (ammo, health, coin) that hops when it appears.
func add_item(item_id: StringName, x: float, y: float = GROUND_Y - 30.0) -> void:
	var item: Node2D = ItemSpawner.create(item_id, Vector2(x, y))
	if item != null:
		add_child(item)


## Row of coins in the air/on the ground.
func add_coins(x: float, y: float, count: int, spacing: float = 36.0) -> void:
	for i: int in count:
		add_child(Coin.create(Vector2(x + spacing * float(i), y - COIN_HEIGHT)))


func add_boss(id: StringName, x: float, y: float = GROUND_Y) -> BaseBoss:
	var boss: BaseBoss = BossFactory.create(id)
	if boss != null:
		boss.position = Vector2(x, y)
		add_child(boss)
	return boss


func add_vehicle(id: StringName, x: float, y: float = GROUND_Y) -> void:
	var vehicle: BaseVehicle = VehicleFactory.create(id)
	if vehicle != null:
		vehicle.position = Vector2(x, y)
		add_child(vehicle)


func add_spikes(x: float, width: float = 100.0) -> void:
	add_child(Spikes.create(Vector2(x, GROUND_Y), width))


func add_sign(x: float, desktop_text: String, touch_text: String = "") -> void:
	var text: String = desktop_text
	if GameManager.touch_controls_enabled() and touch_text != "":
		text = touch_text
	add_child(LevelSign.create(Vector2(x, GROUND_Y), text))


func add_goal(x: float, text: String = "GOAL") -> void:
	goal_x = x
	var goal: Goal = Goal.create(Vector2(x, GROUND_Y), text)
	goal.reached.connect(_on_goal_reached)
	add_child(goal)


# ------------------------------------------------------------ Loop
func _process(delta: float) -> void:
	if player == null:
		return
	var view: Vector2 = get_viewport_rect().size
	_paper.set_scroll((camera.get_screen_center_position() - view * 0.5) * PAPER_PARALLAX)
	_progress_timer -= delta
	if _progress_timer <= 0.0:
		_progress_timer = PROGRESS_INTERVAL
		var ratio: float = clampf(player.global_position.x / maxf(goal_x, 1.0), 0.0, 1.0)
		Events.level_progress_changed.emit(ratio)
	_cull_timer -= delta
	if _cull_timer <= 0.0:
		_cull_timer = CULL_INTERVAL
		_cull_enemies()


func _physics_process(_delta: float) -> void:
	if player == null or player.is_dead:
		return
	_record_safe_spot()
	for node: Node in get_tree().get_nodes_in_group("vehicles"):
		var vehicle: BaseVehicle = node as BaseVehicle
		if vehicle != null and vehicle.global_position.y > GROUND_Y + PIT_KILL_DEPTH:
			vehicle.health.take_damage(vehicle.health.max_health)
	if player.global_position.y > GROUND_Y + PIT_KILL_DEPTH:
		_on_player_fell()


## Distant enemies are disabled to save CPU (important on mobile).
func _cull_enemies() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemies"):
		var enemy: BaseEnemy = node as BaseEnemy
		if enemy == null or enemy.machine == null or enemy.machine.is_in(&"dead"):
			continue
		var near: bool = enemy.global_position.distance_to(player.global_position) < ENEMY_ACTIVATION_DISTANCE
		enemy.process_mode = Node.PROCESS_MODE_INHERIT if near else Node.PROCESS_MODE_DISABLED


func _on_player_fell() -> void:
	if player.in_vehicle != null:
		player.in_vehicle.health.take_damage(player.in_vehicle.health.max_health)
	# A pit costs health, not a life (unless the health runs out)
	player.take_environment_damage(Balance.PIT_FALL_DAMAGE, DamageSource.FALL)
	if player.is_dead:
		return
	player.global_position = _pick_safe_spot(Balance.PIT_RESPAWN_DISTANCE_PX)
	player.velocity = Vector2.ZERO
	player.iframe_timer = FALL_IFRAMES
	player.flash.start_blink(FALL_IFRAMES)
	camera.reset_smoothing()


# ------------------------------------------------------------ Safe ground
## Remembers solid ground the player has stood on (one sample every few pixels walked).
func _record_safe_spot() -> void:
	if player.in_vehicle != null or not player.is_on_floor():
		return
	var spot: Vector2 = player.global_position
	if not _safe_spots.is_empty() and absf(spot.x - _safe_spots.back().x) < Balance.SAFE_SPOT_SPACING_PX:
		return
	if not _is_safe_spot(spot):
		return
	_safe_spots.append(spot)
	if _safe_spots.size() > Balance.SAFE_SPOT_HISTORY:
		_safe_spots.pop_front()


## Ground on both sides (not the edge of a pit) and no hazard nearby.
func _is_safe_spot(spot: Vector2) -> bool:
	for node: Node in get_tree().get_nodes_in_group("hazards"):
		var hazard: Node2D = node as Node2D
		if hazard != null and absf(hazard.global_position.x - spot.x) < Balance.SAFE_SPOT_HAZARD_MARGIN_PX \
				and absf(hazard.global_position.y - spot.y) < Balance.SAFE_SPOT_HAZARD_MARGIN_PX:
			return false
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	for side: float in [-1.0, 1.0]:
		var top: Vector2 = spot + Vector2(side * Balance.SAFE_SPOT_EDGE_MARGIN_PX, -SAFE_PROBE_UP)
		var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(top, top + Vector2(0.0, SAFE_PROBE_UP + SAFE_PROBE_DOWN), Layers.WORLD)
		if space.intersect_ray(query).is_empty():
			return false
	return true


## The most recent safe spot at least `min_distance` px away from the player; the oldest one if none.
func _pick_safe_spot(min_distance: float) -> Vector2:
	var from_x: float = player.global_position.x
	for i: int in range(_safe_spots.size() - 1, -1, -1):
		if absf(_safe_spots[i].x - from_x) >= min_distance:
			return _safe_spots[i]
	return _safe_spots[0] if not _safe_spots.is_empty() else spawn_point


func _on_goal_reached() -> void:
	GameManager.complete_level()


func _on_drop_requested(item_id: StringName, world_position: Vector2) -> void:
	var item: Node2D = ItemSpawner.create(item_id, world_position)
	if item != null:
		add_child.call_deferred(item)


# ------------------------------------------------------------ Public API
## Brings the player back a few meters behind, on safe ground, after losing a life.
func respawn_player() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemy_bullets"):
		node.queue_free()
	var spot: Vector2 = _pick_safe_spot(Balance.RESPAWN_DISTANCE_PX)
	player.revive(spot)
	camera.reset_smoothing()
	Events.player_respawned.emit(spot)
