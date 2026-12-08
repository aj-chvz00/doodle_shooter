class_name GameOverScreen
extends CanvasLayer
## Pantalla de Game Over: reintentar desde el último checkpoint, reiniciar o salir.

const TAUNTS: PackedStringArray = [
	"El maletín sigue brillando. Tú, menos.",
	"Eso no estaba en el guion.",
	"Hasta el boceto a lápiz sobrevive más.",
	"Borrón y cuenta nueva.",
]

var _has_checkpoint: bool = false


static func create(has_checkpoint: bool) -> GameOverScreen:
	var screen: GameOverScreen = GameOverScreen.new()
	screen._has_checkpoint = has_checkpoint
	return screen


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

	var title: Label = UiKit.make_label("¡GAME OVER!", 46, Color(0.7, 0.1, 0.1))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	var taunt: Label = UiKit.make_label(TAUNTS[randi() % TAUNTS.size()], 22)
	taunt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(taunt)
	var coins: Label = UiKit.make_label("Monedas conservadas: la mitad", 20, Color(UiKit.INK, 0.7))
	coins.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(coins)

	var retry_text: String = "Reintentar desde el checkpoint" if _has_checkpoint else "Reintentar desde el inicio"
	box.add_child(UiKit.make_button(retry_text, func() -> void: Events.screen_requested.emit(&"retry", {})))
	box.add_child(UiKit.make_button("Reiniciar nivel", func() -> void: Events.screen_requested.emit(&"restart_level", {})))
	box.add_child(UiKit.make_button("Menú principal", func() -> void: GameManager.return_to_menu()))
