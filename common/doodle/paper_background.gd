class_name PaperBackground
extends CanvasLayer
## Fondo de cuaderno cuadriculado a pantalla completa (shader paper.gdshader).
## set_scroll() desplaza la cuadrícula para dar sensación de parallax.

const SHADER_PATH: String = "res://common/doodle/paper.gdshader"
const LAYER_INDEX: int = -100

var _rect: ColorRect
var _material: ShaderMaterial


func _ready() -> void:
	layer = LAYER_INDEX
	_rect = ColorRect.new()
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_material = ShaderMaterial.new()
	_material.shader = load(SHADER_PATH) as Shader
	_rect.material = _material
	add_child(_rect)
	get_viewport().size_changed.connect(_update_view_size)
	_update_view_size()


func set_scroll(world_offset: Vector2) -> void:
	if _material != null:
		_material.set_shader_parameter("scroll", world_offset)


func _update_view_size() -> void:
	_material.set_shader_parameter("view_size", get_viewport().get_visible_rect().size)
