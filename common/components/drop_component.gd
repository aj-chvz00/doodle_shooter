class_name DropComponent
extends Node
## Botín al morir. No instancia nada: avisa por Events.drop_requested y el
## nivel (Parte 7) crea monedas/items. Mantiene desacoplado al enemigo.

@export var coin_reward: int = 0
## Cada entrada: {"id": StringName, "chance": 0.0-1.0}
@export var drop_table: Array[Dictionary] = []
@export var scatter: float = 24.0


func setup_from(data: EnemyData) -> void:
	coin_reward = data.coin_reward
	drop_table = data.drop_table


func drop(world_position: Vector2) -> void:
	for i: int in coin_reward:
		var offset: Vector2 = Vector2(randf_range(-scatter, scatter), randf_range(-scatter, 0.0))
		Events.drop_requested.emit(&"coin", world_position + offset)
	for entry: Dictionary in drop_table:
		if randf() <= float(entry.get("chance", 0.0)):
			Events.drop_requested.emit(StringName(entry.get("id", &"")), world_position)
