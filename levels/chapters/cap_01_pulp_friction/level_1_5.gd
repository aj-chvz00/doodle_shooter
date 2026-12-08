class_name Level_1_5
extends BaseLevel
## Nivel 1-5: ESQUELETO (pendiente de diseñar). LevelData.implemented = false.
## TODO: construir el nivel con los ayudantes add_* de BaseLevel (ver level_1_1.gd).

func _build_level() -> void:
	add_ground(0.0, level_data.length_px)
	add_goal(level_data.length_px - 300.0)
