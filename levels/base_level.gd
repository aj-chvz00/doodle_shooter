class_name BaseLevel
extends Node2D
## Nivel base de scroll lateral. Construye: fondo de papel con parallax, límites,
## jugador, cámara (CameraRig), HUD, checkpoints, meta y progreso. Los niveles
## concretos extienden esta clase y sobrescriben _build_level() usando los
## ayudantes add_*. GameManager guarda las estadísticas; este nodo solo monta el mundo.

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

var chapter: ChapterData
var level_data: LevelData
var player: Player
var camera: CameraRig
var hud: LevelHud
var respawn_point: Vector2 = Vector2(SPAWN_X, GROUND_Y)
var goal_x: float = 0.0

var _paper: PaperBackground
var _parallax_layers: Array[DoodleParallax] = []
var _checkpoint_reached: bool = false
var _progress_timer: float = 0.0
var _cull_timer: float = 0.0


func setup(chapter_data: ChapterData, level: LevelData) -> void:
	chapter = chapter_data
	level_data = level


func _ready() -> void:
	if level_data == null:
		push_error("BaseLevel sin LevelData")
		return
	_paper = PaperBackground.new()
	add_child(_paper)
	_build_boundaries()
	hud = LevelHud.new()  # Antes que el jugador: así recibe sus señales iniciales
	add_child(hud)
	add_child(TouchControls.new())
	_build_level()
	_build_player()
	_build_parallax()
	Events.drop_requested.connect(_on_drop_requested)
	AudioManager.play_music(level_data.music_id)
	hud.show_intro(level_data)


# ------------------------------------------------------------ Virtuales
## Construye el contenido del nivel (suelo, enemigos, objetos...). Obligatorio.
func _build_level() -> void:
	push_warning("BaseLevel._build_level() sin implementar en %s" % level_data.id)


## Estilo del parallax de fondo: &"alley" o &"highway".
func _parallax_style() -> StringName:
	return &"alley"


# ------------------------------------------------------------ Construcción
func _build_boundaries() -> void:
	var length: float = level_data.length_px
	add_child(DoodlePlatform.create(Rect2(-WALL_THICKNESS, GROUND_Y - WALL_HEIGHT + GROUND_HEIGHT, WALL_THICKNESS, WALL_HEIGHT), BLOCK_COLOR))
	add_child(DoodlePlatform.create(Rect2(length, GROUND_Y - WALL_HEIGHT + GROUND_HEIGHT, WALL_THICKNESS, WALL_HEIGHT), BLOCK_COLOR))


func _build_player() -> void:
	player = Player.new()
	player.position = respawn_point
	add_child(player)
	camera = CameraRig.new()
	camera.set_world_limits(0.0, level_data.length_px, CAMERA_LIMIT_TOP, CAMERA_LIMIT_BOTTOM)
	player.add_child(camera)


func _build_parallax() -> void:
	var style: StringName = _parallax_style()
	var far: DoodleParallax = _make_parallax(0.25, style, Color(0.76, 0.82, 0.92), 11)
	var near: DoodleParallax = _make_parallax(0.5, style, Color(0.66, 0.72, 0.84), 22)
	# Las capas de parallax van detrás de todo lo demás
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


# ------------------------------------------------------------ Ayudantes add_*
func add_ground(from_x: float, to_x: float, color: Color = GROUND_COLOR) -> void:
	add_child(DoodlePlatform.create(Rect2(from_x, GROUND_Y, to_x - from_x, GROUND_HEIGHT), color))


func add_block(rect: Rect2, color: Color = BLOCK_COLOR) -> void:
	add_child(DoodlePlatform.create(rect, color))


## Plataforma flotante (y = altura de su superficie).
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


## Objeto suelto (ammo, health, coin) que salta al aparecer.
func add_item(item_id: StringName, x: float, y: float = GROUND_Y - 30.0) -> void:
	var item: Node2D = ItemSpawner.create(item_id, Vector2(x, y))
	if item != null:
		add_child(item)


## Fila de monedas en el aire/suelo.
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


func add_checkpoint(x: float) -> void:
	var checkpoint: Checkpoint = Checkpoint.create(Vector2(x, GROUND_Y))
	checkpoint.reached.connect(_on_checkpoint_reached)
	add_child(checkpoint)


func add_goal(x: float, text: String = "META") -> void:
	goal_x = x
	var goal: Goal = Goal.create(Vector2(x, GROUND_Y), text)
	goal.reached.connect(_on_goal_reached)
	add_child(goal)


# ------------------------------------------------------------ Bucle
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
	for node: Node in get_tree().get_nodes_in_group("vehicles"):
		var vehicle: BaseVehicle = node as BaseVehicle
		if vehicle != null and vehicle.global_position.y > GROUND_Y + PIT_KILL_DEPTH:
			vehicle.health.take_damage(vehicle.health.max_health)
	if player.global_position.y > GROUND_Y + PIT_KILL_DEPTH:
		_on_player_fell()


## Los enemigos lejanos se desactivan para ahorrar CPU (importante en móvil).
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
	player.iframe_timer = 0.0
	player.dash_iframe_timer = 0.0
	if not player.invincible:
		player.health.invulnerable = false
		player.health.take_damage(1)
	if player.is_dead:
		return
	player.global_position = respawn_point
	player.velocity = Vector2.ZERO
	player.iframe_timer = FALL_IFRAMES
	player.flash.start_blink(FALL_IFRAMES)
	camera.reset_smoothing()


func _on_checkpoint_reached(checkpoint: Checkpoint) -> void:
	respawn_point = checkpoint.global_position + Vector2(0.0, -4.0)
	_checkpoint_reached = true
	Events.checkpoint_reached.emit(checkpoint.global_position)


func _on_goal_reached() -> void:
	GameManager.complete_level()


func _on_drop_requested(item_id: StringName, world_position: Vector2) -> void:
	var item: Node2D = ItemSpawner.create(item_id, world_position)
	if item != null:
		add_child.call_deferred(item)


# ------------------------------------------------------------ API pública
func has_checkpoint() -> bool:
	return _checkpoint_reached


## Reaparece en el último checkpoint (o en el inicio) tras un Game Over.
func respawn_player() -> void:
	for node: Node in get_tree().get_nodes_in_group("enemy_bullets"):
		node.queue_free()
	player.revive(respawn_point)
	camera.reset_smoothing()
