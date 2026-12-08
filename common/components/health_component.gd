class_name HealthComponent
extends Node
## Vida de cualquier actor. Emite señales; no conoce a su dueño.

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died

@export var max_health: int = 30
## Mientras sea true ignora todo el daño (i-frames, dash, invencibilidad).
@export var invulnerable: bool = false

var current_health: int = 0
var is_dead: bool = false
var _initialized: bool = false


func _ready() -> void:
	if not _initialized:
		setup(max_health)


## Configura la vida máxima y la rellena (útil al crear actores por código).
func setup(new_max: int) -> void:
	max_health = new_max
	current_health = new_max
	is_dead = false
	_initialized = true
	health_changed.emit(current_health, max_health)


## Aplica daño. Devuelve el daño realmente aplicado (0 si fue ignorado).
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
