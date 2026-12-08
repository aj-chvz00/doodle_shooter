class_name AimArm
extends Node2D
## Brazo + arma que rotan hacia el objetivo. Si apunta a la izquierda se refleja
## en Y para que el arma no quede boca abajo. Origen = hombro.

const ARM_LENGTH: float = 14.0
const ARM_OUTLINE_WIDTH: float = 7.0
const ARM_BODY_WIDTH: float = 4.0
const KICK_RECOVERY_SPEED: float = 90.0
const DEFAULT_KICK: float = 6.0
const DEFAULT_WEAPON_KIND: StringName = &"beretta"
const DEFAULT_WEAPON_SIZE: Vector2 = Vector2(36.0, 18.0)
const DEFAULT_MUZZLE: Vector2 = Vector2(36.0, -5.0)
const FLASH_TIME: float = 0.06
const FLASH_RADIUS: float = 11.0
const FLASH_POINTS: int = 8
const FLASH_COLOR: Color = Color(1.0, 0.85, 0.2)
const FLASH_OUTLINE: Color = Color(0.9, 0.4, 0.1)

var skin: SkinData
var weapon_kind: StringName = DEFAULT_WEAPON_KIND
var weapon_size: Vector2 = DEFAULT_WEAPON_SIZE
var muzzle_offset: Vector2 = DEFAULT_MUZZLE
var _kick: float = 0.0
var _flash_time: float = 0.0


func apply_skin(new_skin: SkinData) -> void:
	skin = new_skin
	queue_redraw()


## Cambia el arma dibujada. null = pistola por defecto.
func set_weapon(data: WeaponData) -> void:
	if data == null:
		weapon_kind = DEFAULT_WEAPON_KIND
		weapon_size = DEFAULT_WEAPON_SIZE
		muzzle_offset = DEFAULT_MUZZLE
	else:
		weapon_kind = data.sprite_kind
		weapon_size = data.sprite_size
		muzzle_offset = data.muzzle_offset
	queue_redraw()


func aim_at(angle: float) -> void:
	rotation = angle
	scale.y = -1.0 if cos(angle) < 0.0 else 1.0


## Retroceso visual al disparar.
func kick(amount: float = DEFAULT_KICK, show_flash: bool = true) -> void:
	_kick = amount
	if show_flash:
		_flash_time = FLASH_TIME
	queue_redraw()


## Posición global de la boca del cañón (para instanciar proyectiles).
func get_muzzle_global() -> Vector2:
	return to_global(Vector2(ARM_LENGTH, 0.0) + muzzle_offset)


func _process(delta: float) -> void:
	if _kick > 0.0 or _flash_time > 0.0:
		_kick = maxf(0.0, _kick - KICK_RECOVERY_SPEED * delta)
		_flash_time = maxf(0.0, _flash_time - delta)
		queue_redraw()


func _draw() -> void:
	var s: SkinData = skin if skin != null else SkinData.new()
	var hand: Vector2 = Vector2(ARM_LENGTH - _kick, 0.0)
	DoodleDraw.line(self, Vector2.ZERO, hand, s.outline_color, ARM_OUTLINE_WIDTH, 0.4, 301)
	DoodleDraw.line(self, Vector2.ZERO, hand, s.body_color, ARM_BODY_WIDTH, 0.3, 302)
	DoodleShapes.draw_weapon(self, weapon_kind, weapon_size, hand)
	if _flash_time > 0.0:
		var star: PackedVector2Array = PackedVector2Array()
		for i: int in FLASH_POINTS * 2:
			var radius: float = FLASH_RADIUS if i % 2 == 0 else FLASH_RADIUS * 0.4
			star.append(hand + muzzle_offset + Vector2.from_angle(TAU * float(i) / float(FLASH_POINTS * 2)) * radius)
		DoodleDraw.shape(self, star, FLASH_COLOR, FLASH_OUTLINE, 1.6, 0.8, 303)
