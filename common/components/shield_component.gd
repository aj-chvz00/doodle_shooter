class_name ShieldComponent
extends Node
## Shield bar of an actor, measured in percent (1 point = 1 %). It absorbs damage BEFORE health
## and does not regenerate by itself: pickups and powerups refill it.
## The bar has two layers: the base layer (blue, up to `max_shield`) and an extra layer on top
## (purple, up to `overcharge_extra`) that only the Double Shield pickup can fill.
## Damage spends the purple layer first. `current_shield` is the TOTAL of both layers.

## `maximum` is the base capacity; `current` can exceed it while the purple layer has points.
signal shield_changed(current: int, maximum: int)
## The shield took damage (`amount` points were absorbed).
signal absorbed(amount: int)

@export var max_shield: int = 0
@export var overcharge_extra: int = 0

var current_shield: int = 0


## Sets the capacities and the starting total (clamped to base + extra).
func setup(new_max: int, start_value: int = 0, new_overcharge: int = 0) -> void:
	max_shield = new_max
	overcharge_extra = new_overcharge
	current_shield = clampi(start_value, 0, total_capacity())
	shield_changed.emit(current_shield, max_shield)


func total_capacity() -> int:
	return max_shield + overcharge_extra


func has_shield() -> bool:
	return current_shield > 0


## True while the purple layer still has points.
func has_overcharge() -> bool:
	return current_shield > max_shield


## Absorbs up to `amount` damage. Returns the damage that was NOT absorbed (goes to health).
func absorb(amount: int) -> int:
	if amount <= 0 or current_shield <= 0:
		return maxi(amount, 0)
	var taken: int = mini(amount, current_shield)
	current_shield -= taken
	absorbed.emit(taken)
	shield_changed.emit(current_shield, max_shield)
	return amount - taken


## Adds shield points. Without `allow_overcharge` the total never goes above the base capacity
## (so a normal pickup cannot refill the purple layer). Returns the points actually added.
func add_percent(percent: int, allow_overcharge: bool = false) -> int:
	if percent <= 0:
		return 0
	var cap: int = total_capacity() if allow_overcharge else max_shield
	var applied: int = mini(percent, cap - current_shield)
	if applied <= 0:
		return 0
	current_shield += applied
	shield_changed.emit(current_shield, max_shield)
	return applied


## Adds base-layer points only (same as add_percent without overcharge).
func restore(amount: int) -> int:
	return add_percent(amount, false)


## Fill ratio of the whole stack (0..1 over the total capacity).
func get_ratio() -> float:
	return float(current_shield) / float(maxi(total_capacity(), 1))
