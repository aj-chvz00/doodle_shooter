class_name PowerupPickup
extends Area2D
## Powerup recogible (insignia flotante). Origen = centro del icono.

const PICKUP_RADIUS: float = 26.0
const ICON_RADIUS: float = 20.0
const BOB_AMPLITUDE: float = 4.0
const BOB_SPEED: float = 3.0
const LABEL_FONT_SIZE: int = 13
const LABEL_OFFSET_Y: float = -30.0
const LABEL_WIDTH: float = 150.0
const LABEL_COLOR: Color = Color(0.1, 0.12, 0.3)

var powerup_id: StringName = &""

var _data: PowerupData
var _time: float = 0.0


static func create(id: StringName, world_position: Vector2) -> PowerupPickup:
	var pickup: PowerupPickup = PowerupPickup.new()
	pickup.powerup_id = id
	pickup.position = world_position
	return pickup


func _ready() -> void:
	_data = GameManager.get_powerup(powerup_id)
	if _data == null:
		push_warning("PowerupPickup: powerup desconocido '%s'" % powerup_id)
		queue_free()
		return
	collision_layer = Layers.PICKUP
	collision_mask = Layers.PLAYER
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = PICKUP_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	add_child(collider)
	body_entered.connect(_on_body_entered)
	material = DoodleDraw.shared_boil_material()


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null:
		return
	player.powerups.apply(_data)
	queue_free()


func _draw() -> void:
	if _data == null:
		return
	var bob: float = sin(_time * BOB_SPEED) * BOB_AMPLITUDE
	PowerupIcons.draw(self, _data.icon_kind, Vector2(0.0, bob), ICON_RADIUS, _data.color, 700)
	draw_string(ThemeDB.fallback_font, Vector2(-LABEL_WIDTH * 0.5, LABEL_OFFSET_Y + bob), _data.display_name,
			HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, LABEL_FONT_SIZE, LABEL_COLOR)
