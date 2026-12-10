class_name TouchControls
extends CanvasLayer
## Controles táctiles para Android e iOS (multitáctil): joystick izquierdo flotante
## (movimiento; hacia abajo = agacharse), joystick derecho flotante (apuntar y
## disparar), botones de salto, dash, recarga, lanzar e interactuar y la ruleta de
## armas (arriba a la derecha): deslizar arriba/abajo sobre ella cambia de arma y un
## toque pasa a la siguiente. Genera las acciones del Input Map, así que el resto del
## juego no sabe que existen. Se muestran según la opción "Controles táctiles"
## (auto = solo móvil). En escritorio con la opción "Siempre" se pueden probar con el ratón.

const LAYER_INDEX: int = 30
const MARGIN: float = 36.0
const STICK_RADIUS: float = 85.0
const BUTTON_RADIUS: float = 42.0
const KNOB_FACTOR: float = 0.42
const MOUSE_TOUCH_INDEX: int = 99
const MOVE_DEADZONE: float = 0.2
const CROUCH_THRESHOLD: float = 0.65
const AIM_DEADZONE: float = 0.25
const FIRE_THRESHOLD: float = 0.45
const BUTTON_HIT_FACTOR: float = 1.15
# Weapon wheel zone (matches the wheel drawn by LevelHud in the top-right corner)
const WHEEL_ZONE_WIDTH: float = 240.0
const WHEEL_ZONE_TOP: float = 96.0
const WHEEL_ZONE_HEIGHT: float = 190.0
const WHEEL_SWIPE_STEP: float = 38.0
const INK: Color = Color(0.10, 0.12, 0.30)
const ACTIONS: PackedStringArray = ["move_left", "move_right", "crouch", "jump", "dash", "reload", "throw", "interact"]


class Widget extends RefCounted:
	var id: StringName = &""
	var is_stick: bool = false
	var label: String = ""
	var action: StringName = &""
	var rest_center: Vector2 = Vector2.ZERO
	var center: Vector2 = Vector2.ZERO
	var radius: float = 40.0
	var knob: Vector2 = Vector2.ZERO
	var zone: Rect2 = Rect2()
	var touch_index: int = -1

	func is_active() -> bool:
		return touch_index != -1


class TouchCanvas extends Control:
	var widgets: Array = []

	func _draw() -> void:
		for item: Variant in widgets:
			var widget: TouchControls.Widget = item as TouchControls.Widget
			if widget.is_stick:
				var c: Vector2 = widget.center if widget.is_active() else widget.rest_center
				draw_circle(c, widget.radius, Color(TouchControls.INK, 0.12))
				draw_arc(c, widget.radius, 0.0, TAU, 48, Color(TouchControls.INK, 0.55), 3.0, true)
				var knob: Vector2 = c + widget.knob
				var knob_radius: float = widget.radius * TouchControls.KNOB_FACTOR
				draw_circle(knob, knob_radius, Color(TouchControls.INK, 0.5 if widget.is_active() else 0.3))
				draw_arc(knob, knob_radius, 0.0, TAU, 32, Color(TouchControls.INK, 0.8), 2.0, true)
				draw_string(ThemeDB.fallback_font, c + Vector2(-widget.radius, widget.radius + 24.0), widget.label,
						HORIZONTAL_ALIGNMENT_CENTER, widget.radius * 2.0, 16, Color(TouchControls.INK, 0.7))
			else:
				var fill: Color = Color(1.0, 0.9, 0.5, 0.65) if widget.is_active() else Color(1.0, 1.0, 1.0, 0.35)
				draw_circle(widget.center, widget.radius, fill)
				draw_arc(widget.center, widget.radius, 0.0, TAU, 40, Color(TouchControls.INK, 0.7), 3.0, true)
				draw_string(ThemeDB.fallback_font, widget.center + Vector2(-widget.radius, 6.0), widget.label,
						HORIZONTAL_ALIGNMENT_CENTER, widget.radius * 2.0, 17, TouchControls.INK)


var _canvas: TouchCanvas
var _widgets: Array = []
var _move: Widget
var _aim: Widget
var _active: bool = false
var _wheel_zone: Rect2 = Rect2()
var _wheel_touch: int = -1
var _wheel_anchor_y: float = 0.0
var _wheel_swiped: bool = false


func _ready() -> void:
	layer = LAYER_INDEX
	WeaponHandler.ensure_input_actions()
	_canvas = TouchCanvas.new()
	_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_canvas)
	_move = _make_stick(&"move", "mover")
	_aim = _make_stick(&"aim", "apuntar / disparar")
	_make_button(&"jump", "SALTO", &"jump")
	_make_button(&"dash", "DASH", &"dash")
	_make_button(&"interact", "E", &"interact")
	_make_button(&"reload", "R", &"reload")
	_make_button(&"throw", "LANZAR", &"throw")
	_canvas.widgets = _widgets
	Events.settings_changed.connect(_apply_settings)
	Events.pause_changed.connect(_on_pause_changed)
	get_viewport().size_changed.connect(_layout)
	_apply_settings()


func _exit_tree() -> void:
	_release_all()


func _make_stick(id: StringName, label: String) -> Widget:
	var widget: Widget = Widget.new()
	widget.id = id
	widget.is_stick = true
	widget.label = label
	_widgets.append(widget)
	return widget


func _make_button(id: StringName, label: String, action: StringName) -> void:
	var widget: Widget = Widget.new()
	widget.id = id
	widget.label = label
	widget.action = action
	_widgets.append(widget)


func _apply_settings() -> void:
	_active = GameManager.touch_controls_enabled()
	visible = _active
	_canvas.modulate.a = float(SaveSystem.get_setting("touch_opacity", 0.6))
	if not _active:
		_release_all()
	_layout()


## Coloca joysticks y botones según el tamaño de pantalla y la opción de tamaño.
func _layout() -> void:
	var view: Vector2 = get_viewport().get_visible_rect().size
	var factor: float = float(SaveSystem.get_setting("touch_scale", 1.0))
	var stick_r: float = STICK_RADIUS * factor
	var button_r: float = BUTTON_RADIUS * factor
	var margin: float = MARGIN * factor
	_move.radius = stick_r
	_move.rest_center = Vector2(margin + stick_r * 1.2, view.y - margin - stick_r * 1.2)
	_move.zone = Rect2(0.0, view.y * 0.35, view.x * 0.38, view.y * 0.65)
	_aim.radius = stick_r
	_aim.rest_center = Vector2(view.x - margin - stick_r * 1.2, view.y - margin - stick_r * 1.2)
	_aim.zone = Rect2(view.x * 0.62, view.y * 0.30, view.x * 0.38, view.y * 0.70)
	_wheel_zone = Rect2(view.x - WHEEL_ZONE_WIDTH, WHEEL_ZONE_TOP, WHEEL_ZONE_WIDTH, WHEEL_ZONE_HEIGHT)
	var row_low: float = view.y - margin - button_r * 1.1
	var row_high: float = view.y - margin - button_r * 3.4
	var positions: Dictionary = {
		&"jump": Vector2(view.x * 0.40, row_low), &"dash": Vector2(view.x * 0.60, row_low),
		&"interact": Vector2(view.x * 0.38, row_high), &"reload": Vector2(view.x * 0.50, row_high),
		&"throw": Vector2(view.x * 0.62, row_high),
	}
	for item: Variant in _widgets:
		var widget: Widget = item as Widget
		if widget.is_stick:
			if not widget.is_active():
				widget.center = widget.rest_center
		else:
			widget.radius = button_r
			widget.center = positions.get(widget.id, Vector2.ZERO) as Vector2
	_canvas.queue_redraw()


# ------------------------------------------------------------ Entrada
func _input(event: InputEvent) -> void:
	if not _active:
		return
	var touch: InputEventScreenTouch = event as InputEventScreenTouch
	if touch != null:
		if touch.pressed:
			_touch_down(touch.index, touch.position)
		else:
			_touch_up(touch.index)
		return
	var drag: InputEventScreenDrag = event as InputEventScreenDrag
	if drag != null:
		_touch_move(drag.index, drag.position)
		return
	if GameManager.is_mobile():
		return  # En móvil el toque ya genera eventos de ratón emulados: se ignoran
	# Prueba en escritorio: el ratón actúa como un dedo
	var mouse_button: InputEventMouseButton = event as InputEventMouseButton
	if mouse_button != null and mouse_button.button_index == MOUSE_BUTTON_LEFT:
		if mouse_button.pressed:
			_touch_down(MOUSE_TOUCH_INDEX, mouse_button.position)
		else:
			_touch_up(MOUSE_TOUCH_INDEX)
		return
	var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
	if mouse_motion != null and (mouse_motion.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_touch_move(MOUSE_TOUCH_INDEX, mouse_motion.position)


func _touch_down(index: int, position: Vector2) -> void:
	# Primero los botones (tienen prioridad sobre las zonas de los joysticks)
	for item: Variant in _widgets:
		var widget: Widget = item as Widget
		if not widget.is_stick and not widget.is_active() \
				and position.distance_to(widget.center) <= widget.radius * BUTTON_HIT_FACTOR:
			widget.touch_index = index
			Input.action_press(widget.action)
			_canvas.queue_redraw()
			return
	# Then the weapon wheel (swipe up/down to change weapon, tap = next)
	if _wheel_touch == -1 and _wheel_zone.has_point(position):
		_wheel_touch = index
		_wheel_anchor_y = position.y
		_wheel_swiped = false
		return
	for item: Variant in _widgets:
		var widget: Widget = item as Widget
		if widget.is_stick and not widget.is_active() and widget.zone.has_point(position):
			widget.touch_index = index
			widget.center = position  # Joystick flotante: nace donde pones el dedo
			widget.knob = Vector2.ZERO
			_canvas.queue_redraw()
			return


func _touch_move(index: int, position: Vector2) -> void:
	if index == _wheel_touch:
		_update_wheel_swipe(position.y)
		return
	for item: Variant in _widgets:
		var widget: Widget = item as Widget
		if widget.is_stick and widget.touch_index == index:
			widget.knob = (position - widget.center).limit_length(widget.radius)
			_apply_stick(widget)
			_canvas.queue_redraw()


func _touch_up(index: int) -> void:
	if index == _wheel_touch:
		if not _wheel_swiped:
			_trigger_action(WeaponHandler.ACTION_NEXT)  # A plain tap = next weapon
		_wheel_touch = -1
		return
	for item: Variant in _widgets:
		var widget: Widget = item as Widget
		if widget.touch_index != index:
			continue
		widget.touch_index = -1
		if widget.is_stick:
			widget.knob = Vector2.ZERO
			widget.center = widget.rest_center
			_apply_stick(widget)
		else:
			Input.action_release(widget.action)
	_canvas.queue_redraw()


## Every WHEEL_SWIPE_STEP pixels of vertical travel moves the wheel one weapon, so a
## long swipe scrolls through several (swipe up = next, swipe down = previous).
func _update_wheel_swipe(y: float) -> void:
	var travelled: float = y - _wheel_anchor_y
	while absf(travelled) >= WHEEL_SWIPE_STEP:
		_trigger_action(WeaponHandler.ACTION_NEXT if travelled < 0.0 else WeaponHandler.ACTION_PREVIOUS)
		var consumed: float = WHEEL_SWIPE_STEP * signf(travelled)
		_wheel_anchor_y += consumed
		travelled -= consumed
		_wheel_swiped = true


## Sends a one-shot press of an Input Map action (WeaponHandler listens for it).
func _trigger_action(action: StringName) -> void:
	var press: InputEventAction = InputEventAction.new()
	press.action = action
	press.pressed = true
	Input.parse_input_event(press)
	var release: InputEventAction = InputEventAction.new()
	release.action = action
	release.pressed = false
	Input.parse_input_event(release)


func _apply_stick(widget: Widget) -> void:
	var v: Vector2 = widget.knob / widget.radius
	if widget.id == &"move":
		if absf(v.x) > MOVE_DEADZONE:
			var strength: float = clampf((absf(v.x) - MOVE_DEADZONE) / (1.0 - MOVE_DEADZONE), 0.0, 1.0)
			if v.x > 0.0:
				Input.action_press("move_right", strength)
				Input.action_release("move_left")
			else:
				Input.action_press("move_left", strength)
				Input.action_release("move_right")
		else:
			Input.action_release("move_left")
			Input.action_release("move_right")
		if v.y > CROUCH_THRESHOLD:
			Input.action_press("crouch")
		else:
			Input.action_release("crouch")
	else:
		# El jugador ignora vectores menores que su zona muerta y conserva la última dirección
		Events.touch_aim_changed.emit(v, v.length() > FIRE_THRESHOLD)


func _on_pause_changed(is_paused: bool) -> void:
	if is_paused:
		_release_all()


## Suelta todo (al pausar, ocultar o salir) para no dejar acciones "pegadas".
func _release_all() -> void:
	for action_name: String in ACTIONS:
		Input.action_release(action_name)
	_wheel_touch = -1
	if _move == null:
		return
	for item: Variant in _widgets:
		var widget: Widget = item as Widget
		widget.touch_index = -1
		widget.knob = Vector2.ZERO
		widget.center = widget.rest_center
	Events.touch_aim_changed.emit(Vector2.ZERO, false)
	if _canvas != null:
		_canvas.queue_redraw()
