class_name Coin
extends FallingPickup
## Moneda. `magnet_range` (estático) lo activa el powerup Imán de monedas.

const SPIN_SPEED: float = 4.0

static var magnet_range: float = 0.0

var value: int = 1


static func create(world_position: Vector2, amount: int = 1) -> Coin:
	var coin: Coin = Coin.new()
	coin.position = world_position
	coin.value = amount
	return coin


func _magnet_radius() -> float:
	return magnet_range


func _collect(_player_node: Player) -> void:
	Events.coin_collected.emit(value)
	AudioManager.play_sfx(&"coin", -4.0, 1.0, 0.1)


func _draw_item() -> void:
	var width: float = maxf(2.0, absf(cos(float(Time.get_ticks_msec()) / 1000.0 * SPIN_SPEED)) * ITEM_RADIUS)
	DoodleDraw.ellipse(self, Vector2.ZERO, Vector2(width, ITEM_RADIUS), Color(1.0, 0.82, 0.2),
			Color(0.45, 0.3, 0.05), 2.0, 0.4, 5)
	if width > 5.0:
		DoodleDraw.line(self, Vector2(0.0, -4.0), Vector2(0.0, 4.0), Color(0.6, 0.4, 0.05), 1.6, 0.2, 6)
