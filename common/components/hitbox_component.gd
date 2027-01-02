class_name HitboxComponent
extends Area2D
## Area that DEALS damage (bullets, explosions, contact, fire zones).
## The owner configures collision_layer/mask according to the project layers.
## With tick_interval > 0, repeatedly damages whatever stays inside (fire).

signal hit_landed(hurtbox: HurtboxComponent, applied: int)

@export var damage: int = 10
@export var damage_type: DamageTypes.Type = DamageTypes.Type.BULLET
## Where the hit comes from (see DamageSource). The player's dash dodges by this kind.
@export var source_kind: StringName = DamageSource.BULLET
## If burn_dps > 0, sets the target on fire on impact (damage over time).
@export var burn_dps: float = 0.0
@export var burn_duration: float = 0.0
## 0 = one hit on entry. > 0 = damage every N seconds while overlapping.
@export var tick_interval: float = 0.0

var _tick_timer: float = 0.0


func _ready() -> void:
	monitoring = true
	monitorable = false
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	if tick_interval <= 0.0 or not monitoring:
		return
	_tick_timer -= delta
	if _tick_timer > 0.0:
		return
	_tick_timer = tick_interval
	for area: Area2D in get_overlapping_areas():
		_try_hit(area)


## Safely enables/disables the hitbox inside physics callbacks.
func set_active(active: bool) -> void:
	set_deferred("monitoring", active)


func _on_area_entered(area: Area2D) -> void:
	if tick_interval > 0.0:
		return  # Handled by _physics_process
	_try_hit(area)


func _try_hit(area: Area2D) -> void:
	if area is HurtboxComponent:
		var hurtbox: HurtboxComponent = area as HurtboxComponent
		var applied: int = hurtbox.receive_hit(self)
		if applied > 0:
			if burn_dps > 0.0:
				hurtbox.apply_burn(burn_dps, burn_duration)
			hit_landed.emit(hurtbox, applied)
		elif applied == HurtboxComponent.ABSORBED:
			hit_landed.emit(hurtbox, 0)  # The shield absorbed the hit: the bullet is consumed
