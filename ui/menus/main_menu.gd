class_name MainMenu
extends MenuScreen
## Main menu: Story, Customization, Options and Quit (hidden on iOS/web).
## Debug builds add Test Arena and Diagnostics.

const TITLE_FONT_SIZE: int = 56


func _title() -> String:
	return "DOODLE SHOOTER"


func _populate() -> void:
	(content.get_child(0) as Label).add_theme_font_size_override("font_size", TITLE_FONT_SIZE)
	var subtitle: Label = UiKit.make_label("notebook run & gun", 22, Color(UiKit.INK, 0.65))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	content.add_child(UiKit.make_button("Story", _open.bind(&"story_select")))
	content.add_child(UiKit.make_button("Customization", _open.bind(&"customization")))
	content.add_child(UiKit.make_button("Options", _open.bind(&"options")))
	if OS.is_debug_build():
		content.add_child(UiKit.make_button("Test arena (debug)", _open.bind(&"test_arena"), Vector2(320.0, 46.0)))
		content.add_child(UiKit.make_button("Diagnostics (debug)", _open.bind(&"diagnostics"), Vector2(320.0, 46.0)))
		content.add_child(UiKit.make_button("Boss: Anton Chigurr (debug)", _start_boss, Vector2(320.0, 46.0)))
	if GameManager.can_quit():
		content.add_child(UiKit.make_button("Quit", _quit))
	var coins: Label = UiKit.make_label("Coins: %d" % SaveSystem.get_coins(), 22, Color(0.55, 0.38, 0.05))
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(coins)


func _open(screen: StringName) -> void:
	Events.screen_requested.emit(screen, {})


## Debug shortcut: jumps straight to the boss level without unlocking it.
func _start_boss() -> void:
	for chapter: ChapterData in GameManager.get_chapters_sorted():
		for level: LevelData in chapter.levels:
			if level.is_boss_level:
				GameManager.start_level(chapter, level)
				return


func _quit() -> void:
	SaveSystem.save_game()
	get_tree().quit()
