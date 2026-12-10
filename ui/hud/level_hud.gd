class_name LevelHud
extends CanvasLayer
## HUD del nivel: corazones, recarga, monedas, ruleta de armas (arriba a la derecha),
## powerups con temporizador, medidor de progreso, barra de jefe, vida del vehículo,
## cartel de inicio y menú de pausa. Todo se actualiza por señales de Events.

const HEART_SPACING: float = 30.0
const HEART_SIZE: float = 11.0
const POWERUP_SPACING: float = 50.0
const POWERUP_ICON_RADIUS: float = 18.0
const INTRO_HOLD_TIME: float = 2.2
const INTRO_FADE_TIME: float = 0.8
const RELOAD_BAR_SIZE: Vector2 = Vector2(160.0, 8.0)
const MARGIN: float = 16.0
const DIALOGUE_LINE_TIME: float = 2.6
const DIALOGUE_WIDTH: float = 640.0
const DIALOGUE_BOTTOM_OFFSET: float = -90.0


# ----------------------------------------------------------- Controles propios
class HeartsBar extends Control:
	var current: int = 0
	var maximum: int = 0

	func set_values(new_current: int, new_maximum: int) -> void:
		current = new_current
		maximum = new_maximum
		custom_minimum_size = Vector2(float(maximum) * LevelHud.HEART_SPACING + 8.0, 34.0)
		queue_redraw()

	func _draw() -> void:
		for i: int in maximum:
			var center: Vector2 = Vector2(18.0 + float(i) * LevelHud.HEART_SPACING, 17.0)
			if i < current:
				DoodleShapes.draw_heart(self, center, LevelHud.HEART_SIZE, Color(1.0, 0.25, 0.3), Color(0.5, 0.05, 0.1), i + 1)
			else:
				DoodleShapes.draw_heart(self, center, LevelHud.HEART_SIZE, Color(1.0, 1.0, 1.0, 0.5), Color(0.5, 0.2, 0.25, 0.8), i + 1)


class PowerupBar extends Control:
	var entries: Dictionary = {}  # id -> {"kind", "color", "remaining", "duration"}

	func _process(_delta: float) -> void:
		if not entries.is_empty():
			queue_redraw()

	func _draw() -> void:
		var index: int = 0
		for key: Variant in entries:
			var entry: Dictionary = entries[key]
			var center: Vector2 = Vector2(LevelHud.POWERUP_ICON_RADIUS + 4.0 + float(index) * LevelHud.POWERUP_SPACING, LevelHud.POWERUP_ICON_RADIUS + 4.0)
			PowerupIcons.draw(self, entry["kind"] as StringName, center, LevelHud.POWERUP_ICON_RADIUS, entry["color"] as Color, 40 + index)
			var ratio: float = clampf(float(entry["remaining"]) / maxf(float(entry["duration"]), 0.01), 0.0, 1.0)
			var bar: Rect2 = Rect2(center.x - LevelHud.POWERUP_ICON_RADIUS, center.y + LevelHud.POWERUP_ICON_RADIUS + 4.0, LevelHud.POWERUP_ICON_RADIUS * 2.0, 5.0)
			draw_rect(bar, Color(1.0, 1.0, 1.0, 0.8))
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color(0.3, 0.6, 0.9))
			draw_rect(bar, UiKit.INK, false, 1.2)
			index += 1


class ProgressTrack extends Control:
	var ratio: float = 0.0

	func _draw() -> void:
		var y: float = size.y * 0.5
		var left: float = 16.0
		var right: float = size.x - 16.0
		DoodleDraw.line(self, Vector2(left, y), Vector2(right, y), UiKit.INK, 4.0, 0.8, 71)
		DoodleDraw.line(self, Vector2(left, y), Vector2(lerpf(left, right, ratio), y), Color(0.3, 0.75, 0.35), 6.0, 0.6, 72)
		# Bandera de meta y cabeza del jugador
		DoodleDraw.line(self, Vector2(right, y), Vector2(right, y - 14.0), UiKit.INK, 3.0, 0.3, 73)
		DoodleDraw.shape(self, PackedVector2Array([Vector2(right, y - 14.0), Vector2(right + 12.0, y - 9.0), Vector2(right, y - 4.0)]), Color(1.0, 0.8, 0.2), UiKit.INK, 1.6, 0.3, 74)
		DoodleDraw.ellipse(self, Vector2(lerpf(left, right, ratio), y), Vector2(8.0, 8.0), Color(1.0, 0.93, 0.8), UiKit.INK, 2.2, 0.4, 75)


class BossBar extends Control:
	var boss_name: String = ""
	var ratio: float = 1.0

	func _draw() -> void:
		var bar: Rect2 = Rect2(0.0, 26.0, size.x, 16.0)
		draw_string(ThemeDB.fallback_font, Vector2(0.0, 20.0), boss_name, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, UiKit.INK)
		draw_rect(bar, Color(1.0, 1.0, 1.0, 0.85))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color(0.8, 0.15, 0.15))
		draw_rect(bar, UiKit.INK, false, 2.5)


# --------------------------------------------------------------- Estado
var _root: Control
var _hearts: HeartsBar
var _reload_back: ColorRect
var _reload_fill: ColorRect
var _reload_tween: Tween
var _vehicle_label: Label
var _coin_label: Label
var _wheel: WeaponWheel
var _powerups: PowerupBar
var _progress: ProgressTrack
var _boss: BossBar
var _intro: Label
var _pause_overlay: Control
var _dialogue_panel: PanelContainer
var _dialogue_label: Label
var _dialogue_tween: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_top_left()
	_build_top_right()
	_build_top_center()
	_build_bottom()
	_build_intro()
	_build_dialogue()
	_build_pause_menu()
	Events.player_health_changed.connect(_on_health_changed)
	Events.weapon_changed.connect(_on_weapon_changed)
	Events.weapon_inventory_changed.connect(_on_inventory_changed)
	Events.ammo_changed.connect(_on_ammo_changed)
	Events.reload_started.connect(_on_reload_started)
	Events.coin_collected.connect(_on_coin_collected)
	Events.powerup_started.connect(_on_powerup_started)
	Events.powerup_tick.connect(_on_powerup_tick)
	Events.powerup_ended.connect(_on_powerup_ended)
	Events.level_progress_changed.connect(_on_progress_changed)
	Events.boss_spawned.connect(_on_boss_spawned)
	Events.boss_health_changed.connect(_on_boss_health_changed)
	Events.boss_defeated.connect(_on_boss_defeated)
	Events.boss_dialogue.connect(_on_boss_dialogue)
	Events.vehicle_entered.connect(_on_vehicle_entered)
	Events.vehicle_exited.connect(_on_vehicle_exited)
	Events.vehicle_health_changed.connect(_on_vehicle_health_changed)
	Events.pause_changed.connect(_on_pause_changed)
	Events.back_requested.connect(_toggle_pause)


func _build_top_left() -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	box.offset_left = MARGIN
	box.offset_top = MARGIN * 0.5
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(box)
	_hearts = HeartsBar.new()
	box.add_child(_hearts)
	_reload_back = ColorRect.new()
	_reload_back.custom_minimum_size = RELOAD_BAR_SIZE
	_reload_back.color = Color(1.0, 1.0, 1.0, 0.8)
	_reload_back.visible = false
	box.add_child(_reload_back)
	_reload_fill = ColorRect.new()
	_reload_fill.color = Color(0.3, 0.6, 0.9)
	_reload_fill.size = Vector2(0.0, RELOAD_BAR_SIZE.y)
	_reload_back.add_child(_reload_fill)
	_vehicle_label = UiKit.make_label("", 20, Color(0.1, 0.25, 0.5))
	box.add_child(_vehicle_label)


## Top-right stack: coins, pause button and the weapon wheel. The touch swipe zone in
## TouchControls (WHEEL_ZONE_*) assumes the wheel starts right below the pause button.
func _build_top_right() -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	box.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	box.offset_right = -MARGIN
	box.offset_top = MARGIN * 0.5
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(box)
	_coin_label = UiKit.make_label("Monedas: 0", 24, Color(0.55, 0.38, 0.05))
	_coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(_coin_label)
	box.add_child(UiKit.make_button("Pausa", _toggle_pause, Vector2(110.0, 44.0)))
	_wheel = WeaponWheel.new()
	_wheel.visible = false
	box.add_child(_wheel)


func _build_top_center() -> void:
	_progress = ProgressTrack.new()
	_progress.custom_minimum_size = Vector2(420.0, 32.0)
	_progress.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_progress.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_progress.offset_top = MARGIN * 0.5
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_progress)


func _build_bottom() -> void:
	_powerups = PowerupBar.new()
	_powerups.custom_minimum_size = Vector2(520.0, 64.0)
	_powerups.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_powerups.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_powerups.offset_left = MARGIN
	_powerups.offset_bottom = -MARGIN
	_powerups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_powerups)
	_boss = BossBar.new()
	_boss.custom_minimum_size = Vector2(560.0, 48.0)
	_boss.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_boss.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_boss.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_boss.offset_bottom = -MARGIN
	_boss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_boss.visible = false
	_root.add_child(_boss)


func _build_intro() -> void:
	_intro = UiKit.make_label("", 44)
	_intro.set_anchors_preset(Control.PRESET_CENTER)
	_intro.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_intro.grow_vertical = Control.GROW_DIRECTION_BOTH
	_intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro.add_theme_color_override("font_outline_color", Color.WHITE)
	_intro.add_theme_constant_override("outline_size", 8)
	_intro.modulate.a = 0.0
	_intro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_intro)


func _build_dialogue() -> void:
	_dialogue_panel = UiKit.make_panel()
	_dialogue_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_dialogue_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dialogue_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_dialogue_panel.offset_bottom = DIALOGUE_BOTTOM_OFFSET
	_dialogue_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dialogue_panel.visible = false
	_dialogue_label = UiKit.make_label("", 24)
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.custom_minimum_size = Vector2(DIALOGUE_WIDTH, 0.0)
	_dialogue_panel.add_child(_dialogue_label)
	_root.add_child(_dialogue_panel)


func _build_pause_menu() -> void:
	_pause_overlay = Control.new()
	_pause_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.visible = false
	_root.add_child(_pause_overlay)
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.5)
	_pause_overlay.add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.add_child(center)
	var panel: PanelContainer = UiKit.make_panel()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)
	var title: Label = UiKit.make_label("PAUSA", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	box.add_child(UiKit.make_button("Continuar", func() -> void: GameManager.set_paused(false)))
	box.add_child(UiKit.make_button("Reiniciar nivel", func() -> void: Events.screen_requested.emit(&"restart_level", {})))
	box.add_child(UiKit.make_button("Menú principal", func() -> void: GameManager.return_to_menu()))


# ------------------------------------------------------------------ API
func show_intro(level: LevelData) -> void:
	_intro.text = "NIVEL %s\n%s" % [level.id, level.title]
	if level.intro_text != "":
		_intro.text += "\n\n" + level.intro_text
	_intro.modulate.a = 1.0
	var tween: Tween = create_tween()
	tween.tween_interval(INTRO_HOLD_TIME)
	tween.tween_property(_intro, "modulate:a", 0.0, INTRO_FADE_TIME)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	if GameManager.state == GameManager.GameState.PLAYING:
		GameManager.set_paused(true)
	elif GameManager.state == GameManager.GameState.PAUSED:
		GameManager.set_paused(false)


# ------------------------------------------------------------ Señales
func _on_pause_changed(is_paused: bool) -> void:
	_pause_overlay.visible = is_paused and GameManager.state == GameManager.GameState.PAUSED


func _on_health_changed(current: int, maximum: int) -> void:
	_hearts.set_values(current, maximum)


func _on_weapon_changed(_weapon: WeaponData, _index: int) -> void:
	_reload_back.visible = false


func _on_inventory_changed(states: Array, current_index: int) -> void:
	_wheel.set_inventory(states, current_index)


func _on_ammo_changed(in_mag: int, reserve: int, infinite: bool) -> void:
	_wheel.set_current_ammo(in_mag, reserve, infinite)


func _on_reload_started(duration: float) -> void:
	if _reload_tween != null:
		_reload_tween.kill()
	_reload_back.visible = true
	_reload_fill.size.x = 0.0
	_reload_tween = create_tween()
	_reload_tween.tween_property(_reload_fill, "size:x", RELOAD_BAR_SIZE.x, duration)
	_reload_tween.tween_callback(func() -> void: _reload_back.visible = false)


func _on_coin_collected(_amount: int) -> void:
	_coin_label.text = "Monedas: %d" % GameManager.run_coins


func _on_powerup_started(data: PowerupData, duration: float) -> void:
	_powerups.entries[data.id] = {"kind": data.icon_kind, "color": data.color, "remaining": duration, "duration": duration}


func _on_powerup_tick(id: StringName, remaining: float, duration: float) -> void:
	if _powerups.entries.has(id):
		var entry: Dictionary = _powerups.entries[id]
		entry["remaining"] = remaining
		entry["duration"] = duration


func _on_powerup_ended(data: PowerupData) -> void:
	_powerups.entries.erase(data.id)
	_powerups.queue_redraw()


func _on_progress_changed(ratio: float) -> void:
	_progress.ratio = ratio
	_progress.queue_redraw()


func _on_boss_spawned(boss_name: String, _max_health: int) -> void:
	_boss.boss_name = boss_name
	_boss.ratio = 1.0
	_boss.visible = true
	_boss.queue_redraw()


func _on_boss_health_changed(current: int, maximum: int) -> void:
	_boss.ratio = float(current) / float(maxi(maximum, 1))
	_boss.queue_redraw()


func _on_boss_defeated() -> void:
	_boss.visible = false


## Líneas de diálogo del jefe, una tras otra.
func _on_boss_dialogue(lines: PackedStringArray) -> void:
	if _dialogue_tween != null:
		_dialogue_tween.kill()
	if lines.is_empty():
		return
	_dialogue_panel.visible = true
	_dialogue_tween = create_tween()
	for line: String in lines:
		_dialogue_tween.tween_callback(_dialogue_label.set_text.bind(line))
		_dialogue_tween.tween_interval(DIALOGUE_LINE_TIME)
	_dialogue_tween.tween_callback(_dialogue_panel.hide)


func _on_vehicle_entered(vehicle_name: String) -> void:
	_vehicle_label.text = "%s  (E para bajar)" % vehicle_name


func _on_vehicle_exited() -> void:
	_vehicle_label.text = ""


func _on_vehicle_health_changed(current: int, maximum: int) -> void:
	if _vehicle_label.text != "":
		_vehicle_label.text = "Vehículo %d / %d  (E para bajar)" % [current, maximum]
