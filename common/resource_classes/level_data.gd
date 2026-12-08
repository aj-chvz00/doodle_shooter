class_name LevelData
extends Resource
## Datos de un nivel. El script de nivel concreto se indica en builder_path.

@export var id: StringName = &""  # ej. "1-1"
@export var title: String = ""
@export_multiline var intro_text: String = ""
@export var level_index: int = 1
## Ruta del script (extiende BaseLevel) que construye el nivel.
@export_file("*.gd") var builder_path: String = ""
## false = nivel esqueleto (aparece bloqueado/"próximamente").
@export var implemented: bool = false
@export var is_boss_level: bool = false
@export var unlock_requires: StringName = &""
@export var music_id: StringName = &""
@export var length_px: float = 8000.0
## Para estrellas: tiempo máximo, daño máximo y monedas mínimas.
@export var par_time: float = 120.0
@export var max_damage_for_star: int = 3
@export var coins_for_star: int = 20
