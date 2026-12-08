class_name WeaponState
extends RefCounted
## Estado de un arma equipada: cargador y munición de reserva.

const RESERVE_CAP_FACTOR: int = 2  # Reserva máxima = reserve_ammo x 2

var data: WeaponData
var in_mag: int = 0
var reserve: int = 0


func _init(weapon: WeaponData = null) -> void:
	data = weapon
	if weapon != null:
		in_mag = weapon.magazine_size
		reserve = weapon.reserve_ammo


func is_infinite() -> bool:
	return data != null and data.infinite_ammo


func total_ammo() -> int:
	return in_mag + reserve


func max_reserve() -> int:
	return data.reserve_ammo * RESERVE_CAP_FACTOR


func add_ammo(amount: int) -> void:
	if is_infinite():
		return
	reserve = mini(reserve + amount, max_reserve())


func needs_reload() -> bool:
	return in_mag < data.magazine_size and (reserve > 0 or is_infinite())
