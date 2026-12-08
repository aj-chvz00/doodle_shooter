extends Node
## Persistencia en user://save.json (funciona en Windows, Linux, Android e iOS).
## Guarda con debounce y al pausar/cerrar la app (móviles pueden matar el proceso).

const SAVE_PATH: String = "user://save.json"
const SAVE_VERSION: int = 1
const SAVE_DEBOUNCE_SECONDS: float = 1.0
const DEFAULT_SKIN: String = "soldado_garabato"
const DEFAULT_WEAPON: String = "beretta"

var data: Dictionary = {}
var _save_timer: Timer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_save_timer = Timer.new()
	_save_timer.one_shot = true
	_save_timer.wait_time = SAVE_DEBOUNCE_SECONDS
	_save_timer.timeout.connect(save_game)
	add_child(_save_timer)
	load_game()


func _notification(what: int) -> void:
	# Guardado de seguridad al pausar la app (móvil) o cerrar la ventana (PC)
	if what == NOTIFICATION_APPLICATION_PAUSED \
			or what == NOTIFICATION_APPLICATION_FOCUS_OUT \
			or what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


func _default_data() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": 0,
		"unlocked_skins": [DEFAULT_SKIN],
		"unlocked_weapons": [DEFAULT_WEAPON],
		"selected_skin": DEFAULT_SKIN,
		"starting_weapon": DEFAULT_WEAPON,
		"levels": {},
		"settings": {
			"vol_master": 1.0,
			"vol_music": 0.8,
			"vol_sfx": 1.0,
			"touch_controls": "auto",  # auto | on | off
			"touch_opacity": 0.6,
			"touch_scale": 1.0,
			"show_hitbox": true,
			"screen_shake": true,
		},
	}


func load_game() -> void:
	data = _default_data()
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("SaveSystem: no se pudo abrir el guardado.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if parsed is Dictionary:
		_merge(data, parsed as Dictionary)
	else:
		push_warning("SaveSystem: guardado corrupto, se usan valores por defecto.")


func save_game() -> void:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveSystem: no se pudo escribir el guardado.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


func reset_progress() -> void:
	var settings: Dictionary = data["settings"]
	data = _default_data()
	data["settings"] = settings  # Conserva las opciones
	save_game()
	Events.coins_changed.emit(get_coins())


# Mezcla recursiva: los valores del archivo sobrescriben los por defecto.
func _merge(base: Dictionary, over: Dictionary) -> void:
	for key: Variant in over:
		if base.has(key) and base[key] is Dictionary and over[key] is Dictionary:
			_merge(base[key] as Dictionary, over[key] as Dictionary)
		else:
			base[key] = over[key]


func _queue_save() -> void:
	_save_timer.start()


# --- Monedas ---
func get_coins() -> int:
	return int(data["coins"])


func add_coins(amount: int) -> void:
	data["coins"] = get_coins() + amount
	Events.coins_changed.emit(get_coins())
	_queue_save()


func spend_coins(amount: int) -> bool:
	if get_coins() < amount:
		return false
	data["coins"] = get_coins() - amount
	Events.coins_changed.emit(get_coins())
	save_game()
	return true


# --- Skins y armas ---
func is_skin_unlocked(id: StringName) -> bool:
	return (data["unlocked_skins"] as Array).has(String(id))


func unlock_skin(id: StringName) -> void:
	if not is_skin_unlocked(id):
		(data["unlocked_skins"] as Array).append(String(id))
		save_game()


func is_weapon_unlocked(id: StringName) -> bool:
	return (data["unlocked_weapons"] as Array).has(String(id))


func unlock_weapon(id: StringName) -> void:
	if not is_weapon_unlocked(id):
		(data["unlocked_weapons"] as Array).append(String(id))
		save_game()


func get_selected_skin() -> StringName:
	return StringName(data["selected_skin"] as String)


func set_selected_skin(id: StringName) -> void:
	data["selected_skin"] = String(id)
	_queue_save()


func get_starting_weapon() -> StringName:
	return StringName(data["starting_weapon"] as String)


func set_starting_weapon(id: StringName) -> void:
	data["starting_weapon"] = String(id)
	_queue_save()


# --- Niveles ---
func is_level_completed(level_id: StringName) -> bool:
	var levels: Dictionary = data["levels"]
	return levels.has(String(level_id)) and bool((levels[String(level_id)] as Dictionary).get("completed", false))


func get_level_stars(level_id: StringName) -> int:
	var levels: Dictionary = data["levels"]
	if not levels.has(String(level_id)):
		return 0
	return int((levels[String(level_id)] as Dictionary).get("stars", 0))


func get_level_best_time(level_id: StringName) -> float:
	var levels: Dictionary = data["levels"]
	if not levels.has(String(level_id)):
		return 0.0
	return float((levels[String(level_id)] as Dictionary).get("best_time", 0.0))


func record_level(level_id: StringName, stars: int, time: float) -> void:
	var key: String = String(level_id)
	var levels: Dictionary = data["levels"]
	var prev: Dictionary = levels.get(key, {})
	var best_stars: int = maxi(int(prev.get("stars", 0)), stars)
	var best_time: float = float(prev.get("best_time", 0.0))
	if best_time <= 0.0 or time < best_time:
		best_time = time
	levels[key] = {"completed": true, "stars": best_stars, "best_time": best_time}
	save_game()


# --- Opciones ---
func get_setting(key: String, default_value: Variant = null) -> Variant:
	return (data["settings"] as Dictionary).get(key, default_value)


func set_setting(key: String, value: Variant) -> void:
	(data["settings"] as Dictionary)[key] = value
	Events.settings_changed.emit()
	_queue_save()
