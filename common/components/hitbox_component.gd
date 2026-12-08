class_name HitboxComponent
extends Area2D
## Zona que HACE daño (balas, explosiones, contacto, zonas de fuego).
## Configura collision_layer/mask desde el dueño según las capas del proyecto.
## Con tick_interval > 0 aplica daño repetido a lo que siga dentro (fuego).

signal hit_landed(hurtbox: HurtboxComponent, applied: int)

@export var damage: int = 10
@export var damage_type: DamageTypes.Type = DamageTypes.Type.BULLET
## Si burn_dps > 0, al impactar prende al objetivo (daño en el tiempo).
@export var burn_dps: float = 0.0
@export var burn_duration: float = 0.0
## 0 = un golpe al entrar. > 0 = daño cada N segundos mientras solape.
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


## Activa/desactiva el hitbox de forma segura dentro de callbacks de física.
func set_active(active: bool) -> void:
	set_deferred("monitoring", active)


func _on_area_entered(area: Area2D) -> void:
	if tick_interval > 0.0:
		return  # Lo gestiona _physics_process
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
			hit_landed.emit(hurtbox, 0)  # El escudo absorbió el golpe: la bala se consume
