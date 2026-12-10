class_name WeaponFactory
extends RefCounted
## Builds WeaponData variants from a registered weapon, so player, enemies and
## vehicles all share ONE weapon data model. An enemy that carries an AK-47 holds a
## tuned copy of the AK-47 resource, never a hand-written stub, and drops the real
## AK-47 when it dies (see source_id()).
##
## Enemy copies are scaled so they are fair to dodge and fit the player's health
## scale (hearts, not HP): slower bullets, same range, damage clamped.
## Any field can be overridden: WeaponFactory.for_enemy(ak47, {"fire_rate": 3.0}).

const ENEMY_ID_PREFIX: String = "enemy_"
const VARIANT_ID_PREFIX: String = "variant_"
const ENEMY_DAMAGE_DIVISOR: float = 20.0
const ENEMY_MAX_DAMAGE: int = 2
const ENEMY_BULLET_SPEED_SCALE: float = 0.35
const ENEMY_MIN_BULLET_SPEED: float = 240.0
const ENEMY_MAX_BULLET_SPEED: float = 520.0
const ENEMY_MAX_LIFETIME: float = 3.0


## Plain copy with overrides (full stats kept). Used e.g. for vehicle guns.
static func variant(base: WeaponData, overrides: Dictionary = {}) -> WeaponData:
	if base == null:
		push_warning("WeaponFactory.variant: base weapon is null")
		return null
	var weapon: WeaponData = base.duplicate() as WeaponData
	weapon.id = StringName(VARIANT_ID_PREFIX + String(base.id))
	_apply_overrides(weapon, overrides)
	return weapon


## Copy tuned for enemy use, then overrides applied on top.
static func for_enemy(base: WeaponData, overrides: Dictionary = {}) -> WeaponData:
	if base == null:
		push_warning("WeaponFactory.for_enemy: base weapon is null")
		return null
	var weapon: WeaponData = base.duplicate() as WeaponData
	weapon.id = StringName(ENEMY_ID_PREFIX + String(base.id))
	weapon.damage = clampi(ceili(float(base.damage) / ENEMY_DAMAGE_DIVISOR), 1, ENEMY_MAX_DAMAGE)
	if _scales_with_enemy_speed(base):
		var speed: float = clampf(base.bullet_speed * ENEMY_BULLET_SPEED_SCALE, ENEMY_MIN_BULLET_SPEED, ENEMY_MAX_BULLET_SPEED)
		# Keep the same effective range at the lower speed
		weapon.bullet_lifetime = minf(base.bullet_lifetime * base.bullet_speed / speed, ENEMY_MAX_LIFETIME)
		weapon.bullet_speed = speed
	_apply_overrides(weapon, overrides)
	return weapon


## Id of the real registered weapon a copy was derived from ("enemy_ak47" -> "ak47").
## Survives being saved as .tres because it only depends on the id naming.
static func source_id(weapon: WeaponData) -> StringName:
	if weapon == null:
		return &""
	var text: String = String(weapon.id)
	if text.begins_with(ENEMY_ID_PREFIX):
		return StringName(text.trim_prefix(ENEMY_ID_PREFIX))
	if text.begins_with(VARIANT_ID_PREFIX):
		return StringName(text.trim_prefix(VARIANT_ID_PREFIX))
	return weapon.id


# Flames and lobbed weapons keep their own speed (their feel depends on it)
static func _scales_with_enemy_speed(weapon: WeaponData) -> bool:
	var unscaled: Array = [WeaponData.PROJ_FLAME, WeaponData.PROJ_GRENADE, WeaponData.PROJ_MOLOTOV]
	return not unscaled.has(weapon.projectile_kind)


static func _apply_overrides(weapon: WeaponData, overrides: Dictionary) -> void:
	for key: Variant in overrides:
		weapon.set(String(key), overrides[key])
