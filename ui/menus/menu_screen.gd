class_name MenuScreen
extends Control
## Base for menu screens: a centered paper panel with a title and a `content`
## column. Subclasses override _title() and _populate().

const SEPARATION: int = 12
const TITLE_SIZE: int = 40

var content: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = UiKit.make_panel()
	center.add_child(panel)
	content = VBoxContainer.new()
	content.add_theme_constant_override("separation", SEPARATION)
	panel.add_child(content)
	var title: Label = UiKit.make_label(_title(), TITLE_SIZE)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(title)
	_populate()


func _title() -> String:
	return ""


func _populate() -> void:
	pass


func add_back_button(text: String = "Back") -> void:
	content.add_child(UiKit.make_button(text, go_back))


func go_back() -> void:
	Events.screen_requested.emit(&"main_menu", {})
