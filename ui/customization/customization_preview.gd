class_name CustomizationPreview
extends Control
## Muñeco de vista previa (el mismo dibujo del jugador, ampliado) para ver la skin
## y el arma antes de comprarlas o equiparlas.

const PREVIEW_SIZE: Vector2 = Vector2(360.0, 300.0)
const RIG_SCALE: float = 2.4
const RIG_POSITION: Vector2 = Vector2(110.0, 270.0)
const SHOULDER: Vector2 = Vector2(0.0, -30.0)

var _visual: PlayerVisual
var _arm: AimArm


func _init() -> void:
	custom_minimum_size = PREVIEW_SIZE


func _ready() -> void:
	var rig: Node2D = Node2D.new()
	rig.material = DoodleDraw.make_boil_material()
	rig.scale = Vector2(RIG_SCALE, RIG_SCALE)
	rig.position = RIG_POSITION
	add_child(rig)
	_visual = PlayerVisual.new()
	_visual.use_parent_material = true
	rig.add_child(_visual)
	_arm = AimArm.new()
	_arm.use_parent_material = true
	_arm.position = SHOULDER
	rig.add_child(_arm)
	_arm.aim_at(0.0)


func show_skin(skin: SkinData) -> void:
	_visual.apply_skin(skin)
	_arm.apply_skin(skin)


func show_weapon(weapon: WeaponData) -> void:
	_arm.set_weapon(weapon)
