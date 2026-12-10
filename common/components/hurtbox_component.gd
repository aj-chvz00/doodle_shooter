class_name HurtboxComponent
extends Area2D
## Area that RECEIVES damage. Applies resistances (EnemyData) and delegates to HealthComponent.

## Value returned by receive_hit() when a shield absorbs the hit.
const ABSORBED: int = -1

signal hurt(applied: int, hitbox: HitboxComponent)
## A shield absorbed a hit (`remaining_hits` left).
signal absorbed(remaining_hits: int)
## Continuous burn damage (no associated hitbox).
signal burned(applied: int)

@export var health: HealthComponent
@export var enabled: bool = true

## Optional: resistances per damage type (enemies).
var enemy_data: EnemyData
## Global multiplier (e.g. powerups or external shields).
var damage_multiplier: float = 1.0
## Hits absorbed by the paper shield (powerup).
var shield_hits: int = 0

var _burn: BurnComponent


func _ready() -> void:
	monitoring = false
	monitorable = true


## Called by a HitboxComponent. Returns the damage applied.
func receive_hit(hitbox: HitboxComponent) -> int:
	if not enabled or health == null or hitbox.damage <= 0:
		return 0
	if health.invulnerable or health.is_dead:
		return 0
	if shield_hits > 0:
		shield_hits -= 1
		absorbed.emit(shield_hits)
		return ABSORBED
	var amount: int = maxi(1, roundi(float(hitbox.damage) * get_multiplier(hitbox.damage_type)))
	var applied: int = health.take_damage(amount)
	if applied > 0:
		hurt.emit(applied, hitbox)
	return applied


## Total multiplier for a damage type (resistances x global multiplier).
func get_multiplier(type: DamageTypes.Type) -> float:
	var multiplier: float = damage_multiplier
	if enemy_data != null:
		multiplier *= enemy_data.damage_multiplier(type)
	return multiplier


## Sets the target on fire: damage over time for up to `duration` seconds.
func apply_burn(dps: float, duration: float) -> void:
	if not enabled or health == null or health.is_dead or dps <= 0.0:
		return
	if _burn == null or not is_instance_valid(_burn):
		_burn = BurnComponent.new()
		_burn.hurtbox = self
		add_child(_burn)
	_burn.ignite(dps, duration)


## Applies an already-multiplied burn tick (called by BurnComponent).
func receive_burn(amount: int) -> int:
	if not enabled or health == null:
		return 0
	var applied: int = health.take_damage(amount)
	if applied > 0:
		burned.emit(applied)
	return applied


func set_enabled(value: bool) -> void:
	enabled = value
