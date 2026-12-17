class_name EnergyComponent
extends Node
## Energy bar of an actor (spent by dashes and similar abilities).
## It does NOT regenerate on its own: it is refilled by energy pickups (yellow bolt).
## Slow regeneration is reserved for the maximum energy upgrade level: set
## `regen_per_second` above 0 from that upgrade (0 = no regeneration, the default).

signal energy_changed(current: int, maximum: int)

@export var max_energy: int = 100
## Points regained per second. Stays 0 until the max-level energy upgrade enables it.
@export var regen_per_second: float = 0.0

var current_energy: int = 0

var _regen_remainder: float = 0.0


func _process(delta: float) -> void:
	if regen_per_second <= 0.0 or current_energy >= max_energy:
		return
	_regen_remainder += regen_per_second * delta
	var whole: int = floori(_regen_remainder)
	if whole > 0:
		_regen_remainder -= float(whole)
		restore(whole)


## Sets the maximum and fills it.
func setup(new_max: int) -> void:
	max_energy = new_max
	current_energy = new_max
	_regen_remainder = 0.0
	energy_changed.emit(current_energy, max_energy)


func can_spend(amount: int) -> bool:
	return current_energy >= amount


## Spends energy if there is enough. Returns false (and spends nothing) otherwise.
func try_spend(amount: int) -> bool:
	if amount <= 0:
		return true
	if current_energy < amount:
		return false
	current_energy -= amount
	energy_changed.emit(current_energy, max_energy)
	return true


## Adds energy (up to the maximum). Returns the points actually added.
func restore(amount: int) -> int:
	if amount <= 0:
		return 0
	var applied: int = mini(amount, max_energy - current_energy)
	if applied <= 0:
		return 0
	current_energy += applied
	energy_changed.emit(current_energy, max_energy)
	return applied


func get_ratio() -> float:
	return float(current_energy) / float(maxi(max_energy, 1))
