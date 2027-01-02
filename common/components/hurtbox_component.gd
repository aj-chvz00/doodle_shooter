class_name HurtboxComponent
extends Area2D
## Area that RECEIVES damage. Applies resistances (EnemyData) and delegates to HealthComponent.

## Value returned by receive_hit() when the shield absorbs the whole hit.
const ABSORBED: int = -1

signal hurt(applied: int, hitbox: HitboxComponent)
## A hit that was not dodged or ignored: `amount` is the damage before the shield.
signal hit_received(amount: int, source_kind: StringName)
## A hit was ignored because its kind is in `dodge_kinds` (the player's dash).
signal dodged(hitbox: HitboxComponent)
## Continuous burn damage (no associated hitbox).
signal burned(applied: int)

@export var health: HealthComponent
@export var enabled: bool = true

## Optional: resistances per damage type (enemies).
var enemy_data: EnemyData
## Global multiplier (e.g. powerups or external shields).
var damage_multiplier: float = 1.0
## Optional shield bar: absorbs damage before it reaches health (the player).
var shield: ShieldComponent
## Damage kinds (DamageSource) ignored right now. The hit passes through without damage.
var dodge_kinds: Array[StringName] = []

var _burn: BurnComponent


func _ready() -> void:
	monitoring = false
	monitorable = true


## Called by a HitboxComponent. Returns the damage applied.
func receive_hit(hitbox: HitboxComponent) -> int:
	if not enabled or health == null or hitbox.damage <= 0:
		return 0
	if health.is_dead:
		return 0
	if hitbox.source_kind in dodge_kinds:
		dodged.emit(hitbox)
		return 0
	if health.invulnerable:
		return 0
	var amount: int = maxi(1, roundi(float(hitbox.damage) * get_multiplier(hitbox.damage_type)))
	hit_received.emit(amount, hitbox.source_kind)
	if shield != null and shield.has_shield():
		amount = shield.absorb(amount)
		if amount <= 0:
			return ABSORBED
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
	if not enabled or health == null or DamageSource.FIRE in dodge_kinds:
		return 0
	if shield != null and shield.has_shield():
		amount = shield.absorb(amount)
		if amount <= 0:
			return 0
	var applied: int = health.take_damage(amount)
	if applied > 0:
		burned.emit(applied)
	return applied


func set_enabled(value: bool) -> void:
	enabled = value
