class_name LevelHud
extends CanvasLayer
## Level HUD: health, shield and energy bars, reload, coins, weapon wheel (top right),
## timed powerups, progress meter, boss bar, vehicle health,
## start banner and pause menu. Everything updates through Events signals.

const BAR_PIXELS_PER_POINT: float = 2.0
const BAR_HEIGHT: float = 16.0
const BAR_ICON_WIDTH: float = 32.0
const BAR_ICON_SIZE: float = 11.0
const SHIELD_COLOR: Color = Color(0.35, 0.65, 0.95)
const ENERGY_COLOR: Color = Color(1.0, 0.85, 0.15)
const HEALTH_COLOR: Color = Color(0.95, 0.25, 0.3)
const HEALTH_OK_COLOR: Color = Color(0.35, 0.8, 0.35)
const HEALTH_WARN_COLOR: Color = Color(0.98, 0.82, 0.2)
const HEALTH_CRITICAL_FLASH_COLOR: Color = Color(1.0, 0.75, 0.75)
const SHIELD_OVERCHARGE_COLOR: Color = Color(0.62, 0.3, 0.88)
const ENERGY_INFINITE_COLOR: Color = Color(1.0, 0.97, 0.6)
const LIVES_TEXT_WIDTH: float = 64.0
const LIVES_FONT_SIZE: int = 24
const POWERUP_SPACING: float = 50.0
const POWERUP_ICON_RADIUS: float = 18.0
const INTRO_HOLD_TIME: float = 2.2
const INTRO_FADE_TIME: float = 0.8
const RELOAD_BAR_SIZE: Vector2 = Vector2(160.0, 8.0)
const MARGIN: float = 16.0
const DIALOGUE_LINE_TIME: float = 2.6
const DIALOGUE_WIDTH: float = 640.0
const DIALOGUE_BOTTOM_OFFSET: float = -90.0


# ----------------------------------------------------------- Own controls
class StatBar extends Control:
	## One stat bar: an icon (heart / shield / bolt) next to a bar whose length
	## shows the capacity and whose fill shows the current value.
	var kind: StringName = &"health"
	var fill_color: Color = Color(1.0, 0.25, 0.3)
	var current: int = 0
	var maximum: int = 0
	## Energy bar while the Infinite Energy powerup is active.
	var infinite: bool = false

	func set_values(new_current: int, new_maximum: int) -> void:
		current = new_current
		maximum = new_maximum
		custom_minimum_size = Vector2(LevelHud.BAR_ICON_WIDTH + float(maximum) * LevelHud.BAR_PIXELS_PER_POINT + 8.0,
				LevelHud.BAR_HEIGHT + 12.0)
		# Only the critical health bar and the infinite energy bar animate
		set_process(_is_critical() or infinite)
		queue_redraw()

	func set_infinite(value: bool) -> void:
		infinite = value
		set_process(_is_critical() or infinite)
		queue_redraw()

	func _ready() -> void:
		set_process(false)

	func _process(_delta: float) -> void:
		queue_redraw()

	func _ratio() -> float:
		return clampf(float(current) / maxf(float(maximum), 1.0), 0.0, 1.0)

	func _is_critical() -> bool:
		return kind == &"health" and current > 0 and _ratio() <= Balance.HEALTH_CRITICAL_RATIO

	## Green, then yellow, then red as health drops; flashes while critical.
	func _health_color() -> Color:
		var ratio: float = _ratio()
		if ratio <= Balance.HEALTH_RED_RATIO:
			if _is_critical() and fmod(float(Time.get_ticks_msec()) / 1000.0 * Balance.HEALTH_CRITICAL_BLINK_HZ, 1.0) < 0.5:
				return LevelHud.HEALTH_CRITICAL_FLASH_COLOR
			return LevelHud.HEALTH_COLOR
		if ratio <= Balance.HEALTH_YELLOW_RATIO:
			return LevelHud.HEALTH_WARN_COLOR
		return LevelHud.HEALTH_OK_COLOR

	func _draw() -> void:
		var icon_center: Vector2 = Vector2(LevelHud.BAR_ICON_WIDTH * 0.5, size.y * 0.5)
		match kind:
			&"health":
				DoodleShapes.draw_heart(self, icon_center, LevelHud.BAR_ICON_SIZE, Color(1.0, 0.25, 0.3), Color(0.5, 0.05, 0.1), 1)
			&"shield":
				_draw_shield_icon(icon_center)
			&"energy":
				DoodleShapes.draw_bolt(self, icon_center, LevelHud.BAR_ICON_SIZE, Color(1.0, 0.85, 0.15), Color(0.55, 0.4, 0.0), 3)
		var bar: Rect2 = Rect2(LevelHud.BAR_ICON_WIDTH, (size.y - LevelHud.BAR_HEIGHT) * 0.5,
				float(maximum) * LevelHud.BAR_PIXELS_PER_POINT, LevelHud.BAR_HEIGHT)
		draw_rect(bar, Color(1.0, 1.0, 1.0, 0.8))
		var color: Color = fill_color
		if kind == &"health":
			color = _health_color()
		var ratio: float = _ratio()
		if infinite:
			color = LevelHud.ENERGY_INFINITE_COLOR if fmod(float(Time.get_ticks_msec()) / 400.0, 1.0) < 0.5 else fill_color
			ratio = 1.0
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), color)
		# Extra layer (purple) painted over the base layer: it is spent first, revealing the blue below
		if current > maximum:
			var extra: float = clampf(float(current - maximum) / maxf(float(maximum), 1.0), 0.0, 1.0)
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * extra, bar.size.y)), LevelHud.SHIELD_OVERCHARGE_COLOR)
		draw_rect(bar, UiKit.INK, false, 1.6)

	func _draw_shield_icon(center: Vector2) -> void:
		var unit: float = LevelHud.BAR_ICON_SIZE / 16.0
		var points: PackedVector2Array = PackedVector2Array([
			Vector2(-12.0, -13.0), Vector2(12.0, -13.0), Vector2(12.0, 2.0),
			Vector2(0.0, 15.0), Vector2(-12.0, 2.0)])
		for i: int in points.size():
			points[i] = center + points[i] * unit
		DoodleDraw.shape(self, points, Color(0.55, 0.8, 1.0), Color(0.1, 0.3, 0.6), 1.8, 0.3, 2)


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
		# Goal flag and player head
		DoodleDraw.line(self, Vector2(right, y), Vector2(right, y - 14.0), UiKit.INK, 3.0, 0.3, 73)
		DoodleDraw.shape(self, PackedVector2Array([Vector2(right, y - 14.0), Vector2(right + 12.0, y - 9.0), Vector2(right, y - 4.0)]), Color(1.0, 0.8, 0.2), UiKit.INK, 1.6, 0.3, 74)
		DoodleDraw.ellipse(self, Vector2(lerpf(left, right, ratio), y), Vector2(8.0, 8.0), Color(1.0, 0.93, 0.8), UiKit.INK, 2.2, 0.4, 75)


class LivesCounter extends Control:
	## Heart + "x2": extra lives left (x0 = the last life).
	var lives: int = 0

	func set_lives(value: int) -> void:
		lives = value
		queue_redraw()

	func _draw() -> void:
		var center: Vector2 = Vector2(LevelHud.BAR_ICON_WIDTH * 0.5, size.y * 0.5)
		DoodleShapes.draw_heart(self, center, LevelHud.BAR_ICON_SIZE, Color(1.0, 0.25, 0.3), Color(0.5, 0.05, 0.1), 4)
		draw_string(ThemeDB.fallback_font, Vector2(LevelHud.BAR_ICON_WIDTH + 4.0, size.y * 0.5 + float(LevelHud.LIVES_FONT_SIZE) * 0.35),
				"x%d" % lives, HORIZONTAL_ALIGNMENT_LEFT, LevelHud.LIVES_TEXT_WIDTH, LevelHud.LIVES_FONT_SIZE, UiKit.INK)


class BossBar extends Control:
	var boss_name: String = ""
	var ratio: float = 1.0

	func _draw() -> void:
		var bar: Rect2 = Rect2(0.0, 26.0, size.x, 16.0)
		draw_string(ThemeDB.fallback_font, Vector2(0.0, 20.0), boss_name, HORIZONTAL_ALIGNMENT_CENTER, size.x, 22, UiKit.INK)
		draw_rect(bar, Color(1.0, 1.0, 1.0, 0.85))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * ratio, bar.size.y)), Color(0.8, 0.15, 0.15))
		draw_rect(bar, UiKit.INK, false, 2.5)


# --------------------------------------------------------------- State
var _root: Control
var _health_bar: StatBar
var _shield_bar: StatBar
var _energy_bar: StatBar
var _lives: LivesCounter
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
	Events.player_shield_changed.connect(_on_shield_changed)
	Events.player_energy_changed.connect(_on_energy_changed)
	Events.lives_changed.connect(_on_lives_changed)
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


func _make_stat_bar(parent: Control, kind: StringName, color: Color) -> StatBar:
	var bar: StatBar = StatBar.new()
	bar.kind = kind
	bar.fill_color = color
	parent.add_child(bar)
	return bar


func _build_top_left() -> void:
	var box: VBoxContainer = VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_TOP_LEFT)
	box.offset_left = MARGIN
	box.offset_top = MARGIN * 0.5
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(box)
	_health_bar = _make_stat_bar(box, &"health", HEALTH_COLOR)
	_shield_bar = _make_stat_bar(box, &"shield", SHIELD_COLOR)
	_energy_bar = _make_stat_bar(box, &"energy", ENERGY_COLOR)
	_lives = LivesCounter.new()
	_lives.custom_minimum_size = Vector2(BAR_ICON_WIDTH + LIVES_TEXT_WIDTH, BAR_HEIGHT + 12.0)
	_lives.set_lives(GameManager.extra_lives)
	box.add_child(_lives)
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
	_coin_label = UiKit.make_label("Coins: 0", 24, Color(0.55, 0.38, 0.05))
	_coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	box.add_child(_coin_label)
	box.add_child(UiKit.make_button("Pause", _toggle_pause, Vector2(110.0, 44.0)))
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
	box.add_child(UiKit.make_button("Resume", func() -> void: GameManager.set_paused(false)))
	box.add_child(UiKit.make_button("Restart level", func() -> void: Events.screen_requested.emit(&"restart_level", {})))
	box.add_child(UiKit.make_button("Main menu", func() -> void: GameManager.return_to_menu()))


# ------------------------------------------------------------------ API
func show_intro(level: LevelData) -> void:
	_intro.text = "LEVEL %s\n%s" % [level.id, level.title]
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


# ------------------------------------------------------------ Signals
func _on_pause_changed(is_paused: bool) -> void:
	_pause_overlay.visible = is_paused and GameManager.state == GameManager.GameState.PAUSED


func _on_health_changed(current: int, maximum: int) -> void:
	_health_bar.set_values(current, maximum)


func _on_shield_changed(current: int, maximum: int) -> void:
	_shield_bar.set_values(current, maximum)
	_shield_bar.visible = current > 0  # The shield bar only shows while there is shield


func _on_lives_changed(lives: int) -> void:
	_lives.set_lives(lives)


func _on_energy_changed(current: int, maximum: int) -> void:
	_energy_bar.set_values(current, maximum)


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
	_coin_label.text = "Coins: %d" % GameManager.run_coins


func _on_powerup_started(data: PowerupData, duration: float) -> void:
	if data.effect == PowerupData.Effect.INFINITE_ENERGY:
		_energy_bar.set_infinite(true)
	_powerups.entries[data.id] = {"kind": data.icon_kind, "color": data.color, "remaining": duration, "duration": duration}


func _on_powerup_tick(id: StringName, remaining: float, duration: float) -> void:
	if _powerups.entries.has(id):
		var entry: Dictionary = _powerups.entries[id]
		entry["remaining"] = remaining
		entry["duration"] = duration


func _on_powerup_ended(data: PowerupData) -> void:
	if data.effect == PowerupData.Effect.INFINITE_ENERGY:
		_energy_bar.set_infinite(false)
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


## Boss dialogue lines, one after another.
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
	_vehicle_label.text = "%s  (E to exit)" % vehicle_name


func _on_vehicle_exited() -> void:
	_vehicle_label.text = ""


func _on_vehicle_health_changed(current: int, maximum: int) -> void:
	if _vehicle_label.text != "":
		_vehicle_label.text = "Vehicle %d / %d  (E to exit)" % [current, maximum]
