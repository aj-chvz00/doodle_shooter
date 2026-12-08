class_name MainMenu
extends MenuScreen
## Menú principal: Historia, Personalización, Opciones y Salir (oculto en iOS/web).
## En compilaciones de depuración añade Arena de pruebas y Diagnóstico.

const TITLE_FONT_SIZE: int = 56


func _title() -> String:
	return "DOODLE SHOOTER"


func _populate() -> void:
	(content.get_child(0) as Label).add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	var subtitle: Label = UiKit.make_label("run & gun de cuaderno", 22, Color(UiKit.INK, 0.65))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	content.add_child(UiKit.make_button("Historia", _open.bind(&"story_select")))
	content.add_child(UiKit.make_button("Personalización", _open.bind(&"customization")))
	content.add_child(UiKit.make_button("Opciones", _open.bind(&"options")))
	if OS.is_debug_build():
		content.add_child(UiKit.make_button("Arena de pruebas (debug)", _open.bind(&"test_arena"), Vector2(320.0, 46.0)))
		content.add_child(UiKit.make_button("Diagnóstico (debug)", _open.bind(&"diagnostics"), Vector2(320.0, 46.0)))
		content.add_child(UiKit.make_button("Jefe: Anton Chigurr (debug)", _start_boss, Vector2(320.0, 46.0)))
	if GameManager.can_quit():
		content.add_child(UiKit.make_button("Salir", _quit))
	var coins: Label = UiKit.make_label("Monedas: %d" % SaveSystem.get_coins(), 22, Color(0.55, 0.38, 0.05))
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(coins)


func _open(screen: StringName) -> void:
	Events.screen_requested.emit(screen, {})


## Atajo de depuración: entra directo al nivel del jefe sin desbloquearlo.
func _start_boss() -> void:
	for chapter: ChapterData in GameManager.get_chapters_sorted():
		for level: LevelData in chapter.levels:
			if level.is_boss_level:
				GameManager.start_level(chapter, level)
				return


func _quit() -> void:
	SaveSystem.save_game()
	get_tree().quit()
