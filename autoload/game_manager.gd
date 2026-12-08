extends Node
## Estado global: plataforma, registro de datos (.tres), nivel actual y
## estadísticas de la partida. Calcula estrellas y gestiona victoria/derrota.

enum GameState { MENU, PLAYING, PAUSED, VICTORY, GAME_OVER }

const DIR_WEAPONS: String = "res://data/weapons"
const DIR_VEHICLES: String = "res://data/vehicles"
const DIR_SKINS: String = "res://data/skins"
const DIR_POWERUPS: String = "res://data/powerups"
const DIR_ENEMIES: String = "res://data/enemies"
const DIR_CHAPTERS: String = "res://data/chapters"
# Si faltan .tres, este script (opcional) los crea en memoria.
const DEFAULT_DATA_SCRIPT: String = "res://data/default_data.gd"
const FAIL_COIN_RATIO: float = 0.5  # % de monedas de la run que se conservan al morir
const GAME_OVER_DELAY: float = 1.2  # Tiempo para ver la animación de muerte

var state: GameState = GameState.MENU
var current_chapter: ChapterData
var current_level: LevelData

# Registros id -> Resource
var weapons: Dictionary = {}
var vehicles: Dictionary = {}
var skins: Dictionary = {}
var powerups: Dictionary = {}
var enemies: Dictionary = {}
var chapters: Dictionary = {}

# Estadísticas de la partida en curso
var run_time: float = 0.0
var run_coins: int = 0
var run_damage_taken: int = 0
var run_kills: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_all_data()
	Events.coin_collected.connect(_on_coin_collected)
	Events.player_damaged.connect(_on_player_damaged)
	Events.enemy_killed.connect(_on_enemy_killed)
	Events.player_died.connect(_on_player_died)
	Events.time_scale_requested.connect(_on_time_scale_requested)


func _process(delta: float) -> void:
	if state == GameState.PLAYING:
		run_time += delta


# ---------------------------------------------------------------- Plataforma
func is_mobile() -> bool:
	return OS.has_feature("mobile")  # Android + iOS


func is_desktop() -> bool:
	return OS.has_feature("pc")  # Windows + Linux + macOS


func can_quit() -> bool:
	# iOS no permite botones de "Salir"; en web no tiene sentido.
	return not OS.has_feature("ios") and not OS.has_feature("web")


func touch_controls_enabled() -> bool:
	var mode: String = str(SaveSystem.get_setting("touch_controls", "auto"))
	if mode == "on":
		return true
	if mode == "off":
		return false
	return is_mobile()


# ------------------------------------------------------------------- Datos
func load_all_data() -> void:
	_load_dir(DIR_WEAPONS, weapons)
	_load_dir(DIR_VEHICLES, vehicles)
	_load_dir(DIR_SKINS, skins)
	_load_dir(DIR_POWERUPS, powerups)
	_load_dir(DIR_ENEMIES, enemies)
	_load_dir(DIR_CHAPTERS, chapters)
	# Completa lo que falte con los datos en memoria (si el script existe)
	if ResourceLoader.exists(DEFAULT_DATA_SCRIPT):
		var script: Object = load(DEFAULT_DATA_SCRIPT)
		script.call("populate", self)


func _load_dir(path: String, registry: Dictionary) -> void:
	for file_name: String in DirAccess.get_files_at(path):
		# En exportados (móvil incluido) los recursos aparecen como ".remap"
		var clean: String = file_name.trim_suffix(".remap")
		if not (clean.ends_with(".tres") or clean.ends_with(".res")):
			continue
		var res: Resource = load(path.path_join(clean))
		if res == null:
			continue
		var id: StringName = res.get("id")
		if id != &"":
			registry[id] = res


# Registro manual (lo usa default_data.gd). No sobrescribe lo ya cargado.
func register_resource(kind: StringName, res: Resource) -> void:
	var id: StringName = res.get("id")
	var registry: Dictionary = _registry_for(kind)
	if not registry.has(id):
		registry[id] = res


func _registry_for(kind: StringName) -> Dictionary:
	match kind:
		&"weapon": return weapons
		&"vehicle": return vehicles
		&"skin": return skins
		&"powerup": return powerups
		&"enemy": return enemies
		_: return chapters


func get_weapon(id: StringName) -> WeaponData:
	return weapons.get(id) as WeaponData


func get_skin(id: StringName) -> SkinData:
	return skins.get(id) as SkinData


func get_powerup(id: StringName) -> PowerupData:
	return powerups.get(id) as PowerupData


func get_enemy(id: StringName) -> EnemyData:
	return enemies.get(id) as EnemyData


func get_vehicle(id: StringName) -> VehicleData:
	return vehicles.get(id) as VehicleData


func get_chapters_sorted() -> Array[ChapterData]:
	var list: Array[ChapterData] = []
	for chapter: Variant in chapters.values():
		list.append(chapter as ChapterData)
	list.sort_custom(func(a: ChapterData, b: ChapterData) -> bool:
		return a.chapter_index < b.chapter_index)
	return list


func is_level_unlocked(level: LevelData) -> bool:
	return level.unlock_requires == &"" or SaveSystem.is_level_completed(level.unlock_requires)


func is_chapter_unlocked(chapter: ChapterData) -> bool:
	return chapter.unlock_requires == &"" or SaveSystem.is_level_completed(chapter.unlock_requires)


# ------------------------------------------------------------ Flujo de nivel
func start_level(chapter: ChapterData, level: LevelData) -> void:
	current_chapter = chapter
	current_level = level
	run_time = 0.0
	run_coins = 0
	run_damage_taken = 0
	run_kills = 0
	state = GameState.PLAYING
	set_paused(false)
	Events.level_started.emit(level)
	Events.screen_requested.emit(&"level", {"level": level})


func set_paused(paused: bool) -> void:
	get_tree().paused = paused
	if paused and state == GameState.PLAYING:
		state = GameState.PAUSED
	elif not paused and state == GameState.PAUSED:
		state = GameState.PLAYING
	Events.pause_changed.emit(paused)


func complete_level() -> void:
	reset_time_scale()
	if state != GameState.PLAYING:
		return
	var result: Dictionary = _compute_result(current_level)
	state = GameState.VICTORY
	SaveSystem.add_coins(run_coins)
	SaveSystem.record_level(current_level.id, int(result["stars"]), run_time)
	Events.level_completed.emit(result)
	Events.screen_requested.emit(&"victory", result)


func fail_level() -> void:
	reset_time_scale()
	if state != GameState.PLAYING:
		return
	state = GameState.GAME_OVER
	# Se guarda la parte conservada y se descuenta de la run: si el jugador reintenta
	# desde un checkpoint y gana, no se cuentan dos veces.
	var banked: int = int(floor(float(run_coins) * FAIL_COIN_RATIO))
	SaveSystem.add_coins(banked)
	run_coins -= banked
	Events.game_over.emit()
	Events.screen_requested.emit(&"game_over", {})


## Continúa la partida tras el Game Over (reintento desde checkpoint).
func resume_after_game_over() -> void:
	state = GameState.PLAYING
	get_tree().paused = false


## Siguiente nivel implementado del capítulo actual (null si no hay).
func get_next_level(level: LevelData) -> LevelData:
	if current_chapter == null or level == null:
		return null
	for candidate: LevelData in current_chapter.levels:
		if candidate.level_index == level.level_index + 1 and candidate.implemented:
			return candidate
	return null


func return_to_menu() -> void:
	reset_time_scale()
	state = GameState.MENU
	set_paused(false)
	Events.screen_requested.emit(&"main_menu", {})


# Estrellas: 1 por cada condición cumplida (tiempo, daño, monedas), mínimo 1.
func _compute_result(level: LevelData) -> Dictionary:
	var time_ok: bool = level.par_time <= 0.0 or run_time <= level.par_time
	var damage_ok: bool = run_damage_taken <= level.max_damage_for_star
	var coins_ok: bool = run_coins >= level.coins_for_star
	var stars: int = maxi(1, int(time_ok) + int(damage_ok) + int(coins_ok))
	return {
		"level_id": level.id,
		"stars": stars,
		"time": run_time,
		"coins": run_coins,
		"damage": run_damage_taken,
		"kills": run_kills,
		"time_ok": time_ok,
		"damage_ok": damage_ok,
		"coins_ok": coins_ok,
	}


# Tiempo lento (powerup): ralentiza el juego y el audio
func _on_time_scale_requested(time_scale: float) -> void:
	Engine.time_scale = time_scale
	AudioServer.playback_speed_scale = time_scale


func reset_time_scale() -> void:
	_on_time_scale_requested(1.0)


func _on_player_died() -> void:
	if state != GameState.PLAYING:
		return
	await get_tree().create_timer(GAME_OVER_DELAY).timeout
	fail_level()


func _on_coin_collected(amount: int) -> void:
	run_coins += amount


func _on_player_damaged(amount: int) -> void:
	run_damage_taken += amount


func _on_enemy_killed(_data: EnemyData, _pos: Vector2) -> void:
	run_kills += 1
