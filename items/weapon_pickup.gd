class_name WeaponPickup
extends Area2D
## Arma recogible en el suelo (flota con un vaivén). Se recoge al tocarla
## (auto_pickup) o pulsando "interact". Recoger un arma que ya tienes da munición.
## Origen = suelo, justo debajo del arma.

const PICKUP_RADIUS: float = 34.0
const FLOAT_HEIGHT: float = 30.0
const BOB_AMPLITUDE: float = 4.0
const BOB_SPEED: float = 3.0
const LABEL_FONT_SIZE: int = 14
const LABEL_OFFSET_Y: float = -56.0
const LABEL_WIDTH: float = 160.0
const LABEL_COLOR: Color = Color(0.1, 0.12, 0.3)

var weapon_id: StringName = &""
## true = se recoge al tocarla; false = hay que pulsar "interact".
var auto_pickup: bool = false
## true = desaparece al recogerla; false = expositor reutilizable.
var consumable: bool = true

var _data: WeaponData
var _player: Player
var _time: float = 0.0


static func create(id: StringName, world_position: Vector2, auto: bool = false, one_use: bool = true) -> WeaponPickup:
	var pickup: WeaponPickup = WeaponPickup.new()
	pickup.weapon_id = id
	pickup.position = world_position
	pickup.auto_pickup = auto
	pickup.consumable = one_use
	return pickup


func _ready() -> void:
	_data = GameManager.get_weapon(weapon_id)
	if _data == null:
		push_warning("WeaponPickup: arma desconocida '%s'" % weapon_id)
		queue_free()
		return
	collision_layer = Layers.PICKUP
	collision_mask = Layers.PLAYER
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = PICKUP_RADIUS
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = circle
	collider.position = Vector2(0.0, -FLOAT_HEIGHT)
	add_child(collider)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	material = DoodleDraw.shared_boil_material()


func _process(delta: float) -> void:
	_time += delta
	if _player != null and not auto_pickup and Input.is_action_just_pressed("interact"):
		_collect()
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	var player: Player = body as Player
	if player == null:
		return
	_player = player
	if auto_pickup:
		_collect()


func _on_body_exited(body: Node2D) -> void:
	if body == _player:
		_player = null


func _collect() -> void:
	if _player == null or _data == null:
		return
	_player.weapons.give_weapon(_data)
	AudioManager.play_sfx(&"pickup")
	if consumable:
		queue_free()


func _draw() -> void:
	if _data == null:
		return
	var bob: float = sin(_time * BOB_SPEED) * BOB_AMPLITUDE
	var width: float = _data.sprite_size.x
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(width * 0.3, 4.0), Color(0.0, 0.0, 0.0, 0.12), Color(0.0, 0.0, 0.0, 0.0), 1.0, 0.5, 5)
	DoodleShapes.draw_weapon(self, _data.sprite_kind, _data.sprite_size, Vector2(-width * 0.3, -FLOAT_HEIGHT + bob))
	var text: String = _data.display_name
	if _player != null and not auto_pickup:
		text = "[E] " + text
	draw_string(ThemeDB.fallback_font, Vector2(-LABEL_WIDTH * 0.5, LABEL_OFFSET_Y), text,
			HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, LABEL_FONT_SIZE, LABEL_COLOR)
