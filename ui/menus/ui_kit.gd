class_name UiKit
extends RefCounted
## Interface helpers in a "notebook paper" style: labels, buttons and panels.
## If you add a handwritten font at res://assets/fonts/handwritten.ttf it is used automatically.

const FONT_PATH: String = "res://assets/fonts/handwritten.ttf"
const INK: Color = Color(0.10, 0.12, 0.30)
const PAPER: Color = Color(0.98, 0.96, 0.88)
const PAPER_HOVER: Color = Color(1.0, 0.93, 0.7)
const PAPER_PRESSED: Color = Color(0.9, 0.85, 0.6)
const PAPER_DISABLED: Color = Color(0.85, 0.85, 0.82)
const BORDER_WIDTH: int = 3
const CORNER_RADIUS: int = 8
const BUTTON_MIN_SIZE: Vector2 = Vector2(320.0, 58.0)
const BUTTON_FONT_SIZE: int = 24
const PANEL_MARGIN: int = 20

static var _font: Font
static var _font_checked: bool = false


static func get_font() -> Font:
	if not _font_checked:
		_font_checked = true
		if ResourceLoader.exists(FONT_PATH):
			_font = load(FONT_PATH) as Font
	return _font


static func make_label(text: String, size: int = 24, color: Color = INK) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	var font: Font = get_font()
	if font != null:
		label.add_theme_font_override("font", font)
	return label


static func make_button(text: String, on_press: Callable, min_size: Vector2 = BUTTON_MIN_SIZE) -> Button:
	var button: Button = Button.new()
	button.text = text
	button.custom_minimum_size = min_size
	button.add_theme_font_size_override("font_size", BUTTON_FONT_SIZE)
	for color_name: String in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		button.add_theme_color_override(color_name, INK)
	button.add_theme_color_override("font_disabled_color", Color(INK, 0.45))
	button.add_theme_stylebox_override("normal", _box(PAPER))
	button.add_theme_stylebox_override("hover", _box(PAPER_HOVER))
	button.add_theme_stylebox_override("pressed", _box(PAPER_PRESSED))
	button.add_theme_stylebox_override("focus", _box(PAPER_HOVER))
	button.add_theme_stylebox_override("disabled", _box(PAPER_DISABLED))
	var font: Font = get_font()
	if font != null:
		button.add_theme_font_override("font", font)
	if on_press.is_valid():
		button.pressed.connect(on_press)
	button.pressed.connect(func() -> void: AudioManager.play_sfx(&"click"))
	return button


static func make_panel() -> PanelContainer:
	var panel: PanelContainer = PanelContainer.new()
	var box: StyleBoxFlat = _box(PAPER)
	box.set_content_margin_all(PANEL_MARGIN)
	panel.add_theme_stylebox_override("panel", box)
	return panel


static func _box(fill: Color) -> StyleBoxFlat:
	var box: StyleBoxFlat = StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = INK
	box.set_border_width_all(BORDER_WIDTH)
	box.set_corner_radius_all(CORNER_RADIUS)
	box.set_content_margin_all(8.0)
	return box
