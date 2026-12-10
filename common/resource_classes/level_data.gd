class_name LevelData
extends Resource
## Level data. The concrete level script is given in builder_path.

@export var id: StringName = &""  # e.g. "1-1"
@export var title: String = ""
@export_multiline var intro_text: String = ""
@export var level_index: int = 1
## Path of the script (extends BaseLevel) that builds the level.
@export_file("*.gd") var builder_path: String = ""
## false = skeleton level (shown as locked/"coming soon").
@export var implemented: bool = false
@export var is_boss_level: bool = false
@export var unlock_requires: StringName = &""
@export var music_id: StringName = &""
@export var length_px: float = 8000.0
## For stars: maximum time, maximum damage and minimum coins.
@export var par_time: float = 120.0
@export var max_damage_for_star: int = 3
@export var coins_for_star: int = 20
