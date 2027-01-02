class_name HealthComponent
extends Node
## Health of any actor. Emits signals; does not know its owner.

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died

@export var max_health: int = 30
## While true, ignores all damage (i-frames, dash, invincibility).
@export var invulnerable: bool = false

var current_health: int = 0
var is_dead: bool = false
var _initialized: bool = false


func _ready() -> void:
	if not _initialized:
		setup(max_health)


## Sets max health and fills it (useful when creating actors in code).
func setup(new_max: int) -> void:
	max_health = new_max
	current_health = new_max
	is_dead = false
	_initialized = true
	health_changed.emit(current_health, max_health)


## Applies damage. Returns the damage actually applied (0 if ignored).
func take_damage(amount: int) -> int:
	if invulnerable or is_dead or amount <= 0:
		return 0
	var applied: int = mini(amount, current_health)
	current_health -= applied
	damaged.emit(applied)
	health_changed.emit(current_health, max_health)
	if current_health <= 0:
		is_dead = true
		died.emit()
	return applied


## Changes the maximum (an upgrade). Growing it also fills the new points; shrinking clamps the current value.
func set_max_health(new_max: int) -> void:
	var gain: int = new_max - max_health
	max_health = new_max
	current_health = clampi(current_health + maxi(gain, 0), 0, max_health)
	health_changed.emit(current_health, max_health)


func heal(amount: int) -> void:
	if is_dead or amount <= 0:
		return
	var applied: int = mini(amount, max_health - current_health)
	if applied <= 0:
		return
	current_health += applied
	healed.emit(applied)
	health_changed.emit(current_health, max_health)


func get_ratio() -> float:
	return float(current_health) / float(maxi(max_health, 1))
