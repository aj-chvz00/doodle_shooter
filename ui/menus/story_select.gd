class_name StorySelect
extends MenuScreen
## Modo Historia: capítulo con sus niveles, candados y estrellas. Con varios
## capítulos aparecen flechas para cambiar.

const LEVEL_BUTTON_SIZE: Vector2 = Vector2(440.0, 50.0)
const STAR_SIZE: float = 30.0
const ARROW_SIZE: Vector2 = Vector2(56.0, 44.0)

var _chapters: Array[ChapterData] = []
var _index: int = 0
var _body: VBoxContainer


func _title() -> String:
	return "HISTORIA"


func _populate() -> void:
	_chapters = GameManager.get_chapters_sorted()
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 8)
	content.add_child(_body)
	_rebuild()
	add_back_button()


func _rebuild() -> void:
	for child: Node in _body.get_children():
		child.queue_free()
	if _chapters.is_empty():
		_body.add_child(UiKit.make_label("(sin capítulos cargados)", 22))
		return
	var chapter: ChapterData = _chapters[_index]
	var header: HBoxContainer = HBoxContainer.new()
	header.alignment = BoxContainer.ALIGNMENT_CENTER
	header.add_theme_constant_override("separation", 12)
	_body.add_child(header)
	var previous: Button = UiKit.make_button("<", _change_chapter.bind(-1), ARROW_SIZE)
	previous.disabled = _index == 0
	header.add_child(previous)
	var title: Label = UiKit.make_label("Cap. %d: %s" % [chapter.chapter_index, chapter.title], 28, Color(0.7, 0.2, 0.15))
	title.custom_minimum_size = Vector2(380.0, 0.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header.add_child(title)
	var next: Button = UiKit.make_button(">", _change_chapter.bind(1), ARROW_SIZE)
	next.disabled = _index >= _chapters.size() - 1 or not GameManager.is_chapter_unlocked(_chapters[mini(_index + 1, _chapters.size() - 1)])
	header.add_child(next)
	var subtitle: Label = UiKit.make_label("%s\n%s" % [chapter.subtitle, chapter.description], 18, Color(UiKit.INK, 0.7))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_body.add_child(subtitle)
	for level: LevelData in chapter.levels:
		_body.add_child(_level_row(chapter, level))


func _level_row(chapter: ChapterData, level: LevelData) -> HBoxContainer:
	var row: HBoxContainer = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 10)
	var text: String = "%s  %s" % [level.id, level.title]
	var playable: bool = true
	if not level.implemented:
		text += "   [próximamente]"
		playable = false
	elif not GameManager.is_level_unlocked(level):
		text += "   [bloqueado]"
		playable = false
	var button: Button = UiKit.make_button(text, _start.bind(chapter, level), LEVEL_BUTTON_SIZE)
	button.disabled = not playable
	row.add_child(button)
	var stars: int = SaveSystem.get_level_stars(level.id)
	for i: int in 3:
		row.add_child(StarIcon.new(i < stars, STAR_SIZE))
	return row


func _change_chapter(step: int) -> void:
	_index = clampi(_index + step, 0, _chapters.size() - 1)
	_rebuild()


func _start(chapter: ChapterData, level: LevelData) -> void:
	GameManager.start_level(chapter, level)
