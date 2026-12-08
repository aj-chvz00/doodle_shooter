class_name OptionsMenu
extends MenuScreen
## Opciones: volúmenes, controles táctiles (modo, opacidad, tamaño), mostrar hitbox,
## sacudida de pantalla y borrar progreso. Todo se guarda al instante (SaveSystem).

const SLIDER_SIZE: Vector2 = Vector2(280.0, 30.0)
const LABEL_WIDTH: float = 240.0
const TOUCH_MODES: PackedStringArray = ["auto", "on", "off"]
const TOUCH_MODE_NAMES: PackedStringArray = ["Automático", "Siempre visibles", "Ocultos"]
const RESET_CONFIRM_TIME: float = 3.0

var _reset_button: Button
var _reset_armed: bool = false


func _title() -> String:
	return "OPCIONES"


func _populate() -> void:
	_add_slider("Volumen general", "vol_master", 0.0, 1.0, 0.05, 1.0)
	_add_slider("Música", "vol_music", 0.0, 1.0, 0.05, 0.8)
	_add_slider("Efectos", "vol_sfx", 0.0, 1.0, 0.05, 1.0)
	_add_touch_mode()
	_add_slider("Opacidad táctil", "touch_opacity", 0.2, 1.0, 0.05, 0.6)
	_add_slider("Tamaño táctil", "touch_scale", 0.6, 1.5, 0.05, 1.0)
	_add_toggle("Mostrar hitbox (corazón)", "show_hitbox", true)
	_add_toggle("Sacudida de pantalla", "screen_shake", true)
	_reset_button = UiKit.make_button("Borrar progreso", _on_reset_pressed, Vector2(320.0, 46.0))
	content.add_child(_reset_button)
	add_back_button()


func _row(label_text: String) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	var label: Label = UiKit.make_label(label_text, 22)
	label.custom_minimum_size = Vector2(LABEL_WIDTH, 0.0)
	row.add_child(label)
	content.add_child(row)
	return row


func _add_slider(label_text: String, key: String, min_value: float, max_value: float, step: float, default_value: float) -> void:
	var row: HBoxContainer = _row(label_text)
	var slider: HSlider = HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.value = float(SaveSystem.get_setting(key, default_value))
	slider.custom_minimum_size = SLIDER_SIZE
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(_on_slider_changed.bind(key))
	if key == "vol_sfx":
		slider.drag_ended.connect(_on_sfx_drag_ended)
	row.add_child(slider)


func _add_toggle(label_text: String, key: String, default_value: bool) -> void:
	var row: HBoxContainer = _row(label_text)
	var toggle: CheckButton = CheckButton.new()
	toggle.button_pressed = bool(SaveSystem.get_setting(key, default_value))
	toggle.toggled.connect(_on_toggle_changed.bind(key))
	row.add_child(toggle)


func _add_touch_mode() -> void:
	var row: HBoxContainer = _row("Controles táctiles")
	var options: OptionButton = OptionButton.new()
	for name_text: String in TOUCH_MODE_NAMES:
		options.add_item(name_text)
	var current: int = TOUCH_MODES.find(str(SaveSystem.get_setting("touch_controls", "auto")))
	options.select(maxi(current, 0))
	options.custom_minimum_size = Vector2(SLIDER_SIZE.x, 40.0)
	options.item_selected.connect(_on_touch_mode_selected)
	row.add_child(options)


func _on_slider_changed(value: float, key: String) -> void:
	SaveSystem.set_setting(key, value)


func _on_sfx_drag_ended(_changed: bool) -> void:
	AudioManager.play_sfx(&"coin")


func _on_toggle_changed(pressed: bool, key: String) -> void:
	SaveSystem.set_setting(key, pressed)


func _on_touch_mode_selected(index: int) -> void:
	SaveSystem.set_setting("touch_controls", TOUCH_MODES[index])


func _on_reset_pressed() -> void:
	if not _reset_armed:
		_reset_armed = true
		_reset_button.text = "¿Seguro? Pulsa otra vez"
		get_tree().create_timer(RESET_CONFIRM_TIME).timeout.connect(_disarm_reset)
		return
	SaveSystem.reset_progress()
	_disarm_reset()
	_reset_button.text = "Progreso borrado"


func _disarm_reset() -> void:
	if not is_instance_valid(_reset_button):
		return
	if _reset_armed:
		_reset_armed = false
		if _reset_button.text.begins_with("¿Seguro"):
			_reset_button.text = "Borrar progreso"
