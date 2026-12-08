class_name Level_1_4
extends BaseLevel
## Nivel 1-4: SKELETON (to be designed). LevelData.implemented = false.
## TODO: build the level with the add_* helpers of BaseLevel (see level_1_1.gd).

func _build_level() -> void:
	add_ground(0.0, level_data.length_px)
	add_goal(level_data.length_px - 300.0)
