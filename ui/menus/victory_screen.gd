class_name VictoryScreen
extends CanvasLayer
## Pantalla de victoria: estrellas (tiempo, daño, monedas), estadísticas y botones.

const STAR_POP_TIME: float = 0.3
const STAR_DELAY: float = 0.35

var _result: Dictionary = {}
var _next_level: LevelData


static func create(result: Dictionary, next_level: LevelData) -> VictoryScreen:
	var screen: VictoryScreen = VictoryScreen.new()
	screen._result = result
	screen._next_level = next_level
	return screen


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var level: LevelData = GameManager.current_level
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = UiKit.make_panel()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 12)
	panel.add_child(box)

	var title: Label = UiKit.make_label("¡NIVEL COMPLETADO!", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var subtitle: Label = UiKit.make_label("%s  %s" % [level.id, level.title], 24)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(subtitle)

	var stars_row: HBoxContainer = HBoxContainer.new()
	stars_row.alignment = BoxContainer.ALIGNMENT_CENTER
	stars_row.add_theme_constant_override("separation", 10)
	box.add_child(stars_row)
	var stars: int = int(_result["stars"])
	var tween: Tween = create_tween()
	for i: int in 3:
		var star: StarIcon = StarIcon.new(i < stars, 72.0)
		star.scale = Vector2.ZERO
		stars_row.add_child(star)
		tween.tween_property(star, "scale", Vector2.ONE, STAR_POP_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.0 if i == 0 else STAR_DELAY - STAR_POP_TIME)
		if i < stars:
			tween.tween_callback(func() -> void: AudioManager.play_sfx(&"coin", -2.0, 1.0 + 0.15 * float(i)))

	box.add_child(_condition_line(true, "Completar el nivel"))
	box.add_child(_condition_line(bool(_result["time_ok"]), "Tiempo: %.1f s (objetivo %d s)" % [float(_result["time"]), int(level.par_time)]))
	box.add_child(_condition_line(bool(_result["damage_ok"]), "Daño recibido: %d (máx. %d)" % [int(_result["damage"]), level.max_damage_for_star]))
	box.add_child(_condition_line(bool(_result["coins_ok"]), "Monedas: %d (mín. %d)" % [int(_result["coins"]), level.coins_for_star]))
	var kills: Label = UiKit.make_label("Enemigos derrotados: %d" % int(_result["kills"]), 20)
	kills.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(kills)

	if _next_level != null:
		box.add_child(UiKit.make_button("Siguiente: %s" % _next_level.title, func() -> void:
			Events.screen_requested.emit(&"next_level", {"level": _next_level})))
	box.add_child(UiKit.make_button("Repetir nivel", func() -> void:
		Events.screen_requested.emit(&"restart_level", {})))
	box.add_child(UiKit.make_button("Menú principal", func() -> void: GameManager.return_to_menu()))


func _condition_line(ok: bool, text: String) -> Label:
	var label: Label = UiKit.make_label(("[x]  " if ok else "[ ]  ") + text, 22,
			UiKit.INK if ok else Color(UiKit.INK, 0.55))
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return label
