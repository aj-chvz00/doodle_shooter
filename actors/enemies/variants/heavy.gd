class_name Heavy
extends BaseEnemy
## Heavy/Tank: armor (resists bullets, weak to explosives), slow, machine gun
## with long bullet bursts.

const ARMOR_COLOR: Color = Color(0.55, 0.58, 0.64)


func _build_extra() -> void:
	attack_sfx = &"shoot_smg"


func _draw_accessories(head: Vector2, neck_y: float, hip_y: float, s: float) -> void:
	# Helmet
	var dome: PackedVector2Array = PackedVector2Array()
	for i: int in 11:
		var a: float = PI + PI * float(i) / 10.0
		dome.append(head + Vector2(cos(a), sin(a)) * 14.0 * s)
	DoodleDraw.shape(self, dome, ARMOR_COLOR, DoodleDraw.OUTLINE_COLOR, 2.6, 0.6, 631)
	# Chest plate and shoulder pads
	var plate: PackedVector2Array = DoodleDraw.rect_points(Rect2(Vector2(-9.0, neck_y / s + 1.0) * s, Vector2(18.0, (hip_y - neck_y) / s - 4.0) * s))
	DoodleDraw.shape(self, plate, ARMOR_COLOR, DoodleDraw.OUTLINE_COLOR, 2.4, 0.8, 632)
	DoodleDraw.hatch_rect(self, Rect2(Vector2(-7.0, neck_y / s + 3.0) * s, Vector2(8.0, 10.0) * s), Color(0.1, 0.1, 0.15, 0.4), 4.0, 1.0, 0.3, 633)
