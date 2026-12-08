class_name PatternRunner
extends Node
## Ejecuta BulletPatterns en el tiempo. Hijo del enemigo/jefe: si el dueño muere,
## el runner desaparece y los disparos pendientes se cancelan.
## fire() calcula los disparos y _physics_process los genera cuando les toca.

var _pending: Array[Dictionary] = []
var _elapsed: float = 0.0


## `follow`: si se indica, las balas retardadas salen desde donde esté ese nodo
## (útil para espirales de un jefe que se mueve).
## `start_delay` retrasa todo el patrón (para encadenar varios en un ataque de jefe).
func fire(pattern: BulletPattern, origin: Vector2, target_point: Vector2, follow: Node2D = null, start_delay: float = 0.0) -> void:
	for shot: Dictionary in pattern.compute_shots(origin, target_point):
		_pending.append({
			"time": _elapsed + start_delay + float(shot["delay"]),
			"shot": shot,
			"origin": origin,
			"follow": follow,
		})


func clear() -> void:
	_pending.clear()


func has_pending() -> bool:
	return not _pending.is_empty()


func _physics_process(delta: float) -> void:
	_elapsed += delta
	if _pending.is_empty():
		return
	var due: Array[Dictionary] = []
	var remaining: Array[Dictionary] = []
	for entry: Dictionary in _pending:
		if float(entry["time"]) <= _elapsed:
			due.append(entry)
		else:
			remaining.append(entry)
	_pending = remaining
	for entry: Dictionary in due:
		_spawn(entry)


func _spawn(entry: Dictionary) -> void:
	var owner_node: Node = get_parent()
	var world: Node = owner_node.get_parent() if owner_node != null else null
	if world == null:
		return
	var shot: Dictionary = entry["shot"]
	var position: Vector2 = shot["position"] as Vector2
	var follow: Variant = entry["follow"]
	if not bool(shot["absolute"]) and follow != null and is_instance_valid(follow):
		position += (follow as Node2D).global_position - (entry["origin"] as Vector2)
	var bullet: EnemyBullet = EnemyBullet.new()
	bullet.setup(shot)
	world.add_child(bullet)
	bullet.global_position = position
