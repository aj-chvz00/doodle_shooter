class_name Checkpoint
extends Node2D
## Checkpoint (bandera de papel). Se activa cuando el jugador pasa cerca, incluso
## en vehículo. Avisa por señal; el nivel guarda el punto de reaparición.

signal reached(checkpoint: Checkpoint)

const ACTIVATION_RADIUS: float = 70.0
const POLE_HEIGHT: float = 90.0
const FLAG_SIZE: Vector2 = Vector2(36.0, 24.0)
const OUTLINE: Color = Color(0.1, 0.12, 0.3)

var activated: bool = false

var _player: Player


static func create(world_position: Vector2) -> Checkpoint:
	var checkpoint: Checkpoint = Checkpoint.new()
	checkpoint.position = world_position
	return checkpoint


func _ready() -> void:
	material = DoodleDraw.shared_boil_material()


func _physics_process(_delta: float) -> void:
	if activated:
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Player
	if _player != null and not _player.is_dead \
			and absf(_player.global_position.x - global_position.x) < ACTIVATION_RADIUS \
			and absf(_player.global_position.y - global_position.y) < POLE_HEIGHT * 1.6:
		activated = true
		AudioManager.play_sfx(&"powerup", -4.0, 1.4)
		reached.emit(self)
		queue_redraw()


func _draw() -> void:
	DoodleDraw.line(self, Vector2.ZERO, Vector2(0.0, -POLE_HEIGHT), OUTLINE, 4.0, 0.6, 1)
	var flag_y: float = -POLE_HEIGHT if activated else -POLE_HEIGHT * 0.35
	var color: Color = Color(0.4, 0.8, 0.4) if activated else Color(0.7, 0.7, 0.7)
	var flag: PackedVector2Array = PackedVector2Array([
		Vector2(2.0, flag_y), Vector2(2.0 + FLAG_SIZE.x, flag_y + FLAG_SIZE.y * 0.5), Vector2(2.0, flag_y + FLAG_SIZE.y)])
	DoodleDraw.shape(self, flag, color, OUTLINE, 2.4, 0.6, 2)
	DoodleDraw.ellipse(self, Vector2(0.0, 0.0), Vector2(14.0, 4.0), Color(0.5, 0.45, 0.35), OUTLINE, 2.0, 0.5, 3)
