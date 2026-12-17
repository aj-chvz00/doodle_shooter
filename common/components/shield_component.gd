class_name ShieldComponent
extends Node
## Shield bar of an actor. Absorbs damage BEFORE health. It does not regenerate by
## itself: it is refilled by powerups and pickups. Emits signals; does not know its owner.

signal shield_changed(current: int, maximum: int)
## The shield took damage (`amount` points were absorbed).
signal absorbed(amount: int)

@export var max_shield: int = 0

var current_shield: int = 0


## Sets the maximum and the starting value (clamped to the maximum).
func setup(new_max: int, start_value: int = 0) -> void:
	max_shield = new_max
	current_shield = clampi(start_value, 0, max_shield)
	shield_changed.emit(current_shield, max_shield)


func has_shield() -> bool:
	return current_shield > 0


## Absorbs up to `amount` damage. Returns the damage that was NOT absorbed (goes to health).
func absorb(amount: int) -> int:
	if amount <= 0 or current_shield <= 0:
		return maxi(amount, 0)
	var taken: int = mini(amount, current_shield)
	current_shield -= taken
	absorbed.emit(taken)
	shield_changed.emit(current_shield, max_shield)
	return amount - taken


## Adds shield points (up to the maximum). Returns the points actually added.
func restore(amount: int) -> int:
	if amount <= 0:
		return 0
	var applied: int = mini(amount, max_shield - current_shield)
	if applied <= 0:
		return 0
	current_shield += applied
	shield_changed.emit(current_shield, max_shield)
	return applied


func get_ratio() -> float:
	return float(current_shield) / float(maxi(max_shield, 1))
