class_name PatternRunner
extends Node
## Runs BulletPatterns over time. Child of the enemy/boss: if the owner dies the
## runner disappears and pending shots are cancelled.
## fire() computes the shots up front; _physics_process spawns them when they are due.

var _pending: Array[Dictionary] = []
var _elapsed: float = 0.0


## `follow`: if given, shots keep their offset relative to that node, so a moving
## shooter drags the pattern along. The offset is measured from where `follow`
## was when fire() was called (NOT from `origin`, which is the muzzle, not the node).
## `start_delay` delays the whole pattern (used to chain several patterns in a boss attack).
func fire(pattern: BulletPattern, origin: Vector2, target_point: Vector2, follow: Node2D = null, start_delay: float = 0.0) -> void:
	var follow_start: Vector2 = follow.global_position if follow != null else Vector2.ZERO
	for shot: Dictionary in pattern.compute_shots(origin, target_point):
		_pending.append({
			"time": _elapsed + start_delay + float(shot["delay"]),
			"shot": shot,
			"follow": follow,
			"follow_start": follow_start,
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
		# Move the shot by how far the shooter travelled since the pattern started
		position += (follow as Node2D).global_position - (entry["follow_start"] as Vector2)
	var bullet: EnemyBullet = EnemyBullet.new()
	bullet.setup(shot)
	world.add_child(bullet)
	bullet.global_position = position
