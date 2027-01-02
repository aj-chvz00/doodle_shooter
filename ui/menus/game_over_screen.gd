class_name GameOverScreen
extends CanvasLayer
## Game Over screen (no lives left): back to the level selector or the main menu.
## Starting the level again restores the lives counter to x2.

const TAUNTS: PackedStringArray = [
	"The briefcase still glows. You, less so.",
	"That was not in the script.",
	"Even a pencil sketch lasts longer.",
	"Smudge it out and start over.",
]

static func create() -> GameOverScreen:
	return GameOverScreen.new()


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim: ColorRect = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0.25, 0.0, 0.0, 0.55)
	add_child(dim)
	var center: CenterContainer = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel: PanelContainer = UiKit.make_panel()
	center.add_child(panel)
	var box: VBoxContainer = VBoxContainer.new()
	box.add_theme_constant_override("separation", 14)
	panel.add_child(box)

	var title: Label = UiKit.make_label("GAME OVER!", 46, Color(0.7, 0.1, 0.1))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var taunt: Label = UiKit.make_label(TAUNTS[randi() % TAUNTS.size()], 22)
	taunt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(taunt)
	var coins: Label = UiKit.make_label("Coins kept: half", 20, Color(UiKit.INK, 0.7))
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(coins)

	box.add_child(UiKit.make_button(tr("LEVEL_SELECT"), func() -> void: Events.screen_requested.emit(&"story_select", {})))
	box.add_child(UiKit.make_button("Main menu", func() -> void: GameManager.return_to_menu()))
