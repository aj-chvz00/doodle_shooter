class_name ChapterData
extends Resource
## Capítulo (parodia) dentro de un mundo.

@export var id: StringName = &""
@export var title: String = ""
@export var subtitle: String = ""
@export_multiline var description: String = ""
@export var world_index: int = 1
@export var chapter_index: int = 1
@export var levels: Array[LevelData] = []
@export var boss_id: StringName = &""
@export var theme_color: Color = Color(0.2, 0.25, 0.5)
@export var unlock_requires: StringName = &""
