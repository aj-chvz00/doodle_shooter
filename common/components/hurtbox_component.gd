class_name HurtboxComponent
extends Area2D
## Zona que RECIBE daño. Aplica resistencias (EnemyData) y delega en HealthComponent.

## Valor devuelto por receive_hit() cuando un escudo absorbe el golpe.
const ABSORBED: int = -1

signal hurt(applied: int, hitbox: HitboxComponent)
## Un escudo absorbió un golpe (quedan `remaining_hits`).
signal absorbed(remaining_hits: int)
## Daño continuo por quemadura (sin hitbox asociado).
signal burned(applied: int)

@export var health: HealthComponent
@export var enabled: bool = true

## Opcional: resistencias por tipo de daño (enemigos).
var enemy_data: EnemyData
## Multiplicador global (ej. powerups o escudos externos).
var damage_multiplier: float = 1.0
## Golpes que absorbe el escudo de papel (powerup).
var shield_hits: int = 0

var _burn: BurnComponent


func _ready() -> void:
	monitoring = false
	monitorable = true


## Llamado por un HitboxComponent. Devuelve el daño aplicado.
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


## Multiplicador total para un tipo de daño (resistencias x multiplicador global).
func get_multiplier(type: DamageTypes.Type) -> float:
	var multiplier: float = damage_multiplier
	if enemy_data != null:
		multiplier *= enemy_data.damage_multiplier(type)
	return multiplier


## Prende al objetivo: daño en el tiempo hasta `duration` segundos.
func apply_burn(dps: float, duration: float) -> void:
	if not enabled or health == null or health.is_dead or dps <= 0.0:
		return
	if _burn == null or not is_instance_valid(_burn):
		_burn = BurnComponent.new()
		_burn.hurtbox = self
		add_child(_burn)
	_burn.ignite(dps, duration)


## Aplica un tick de quemadura ya multiplicado (lo llama BurnComponent).
func receive_burn(amount: int) -> int:
	if not enabled or health == null:
		return 0
	var applied: int = health.take_damage(amount)
	if applied > 0:
		burned.emit(applied)
	return applied


func set_enabled(value: bool) -> void:
	enabled = value
