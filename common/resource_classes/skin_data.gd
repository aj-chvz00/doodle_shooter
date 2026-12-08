class_name SkinData
extends Resource
## Aspecto del jugador (paleta + accesorio dibujado proceduralmente).

@export var id: StringName = &""
@export var display_name: String = ""
@export_multiline var description: String = ""
@export var price: int = 0
@export var unlocked_by_default: bool = false
@export var body_color: Color = Color(0.35, 0.55, 0.9)
@export var outline_color: Color = Color(0.1, 0.1, 0.15)
@export var accent_color: Color = Color(0.9, 0.3, 0.3)
## Accesorio: helmet, hat_tie, cowboy_hat, ninja_band
@export var hat_kind: StringName = &"helmet"
