class_name WeaponWheel
extends Control
## Weapon wheel (HUD, top-right). The held weapon is shown large with its ammo, the
## next weapon below and the previous one above, faded. Icons only, no weapon names.
## It reads the live WeaponState objects, so ammo needs no extra plumbing: the HUD
## only has to call set_inventory() and set_current_ammo() on the matching signals.

const WHEEL_SIZE: Vector2 = Vector2(220.0, 140.0)
const SIDE_HEIGHT: float = 34.0
const CURRENT_HEIGHT: float = 64.0
const SLOT_GAP: float = 4.0
const ICON_CENTER_X: float = 66.0
const CURRENT_ICON_WIDTH: float = 96.0
const SIDE_ICON_WIDTH: float = 52.0
const CURRENT_FONT_SIZE: int = 24
const SIDE_FONT_SIZE: int = 16
const SIDE_FADE_ALPHA: float = 0.5
const TEXT_MARGIN: float = 12.0
const EMPTY_COLOR: Color = Color(0.75, 0.1, 0.15)
const INFINITE_TEXT: String = "INF"

var _states: Array = []
var _current: int = -1
var _infinite_boost: bool = false


func _init() -> void:
	custom_minimum_size = WHEEL_SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `states` is the live Array[WeaponState] inventory kept by WeaponHandler.
func set_inventory(states: Array, current_index: int) -> void:
	_states = states
	_current = current_index
	visible = not _states.is_empty() and _current >= 0
	queue_redraw()


## Called on Events.ammo_changed. `infinite` also covers the infinite-ammo powerup.
func set_current_ammo(_in_mag: int, _reserve: int, infinite: bool) -> void:
	var state: WeaponState = _current_state()
	_infinite_boost = infinite and state != null and not state.is_infinite()
	queue_redraw()


func _current_state() -> WeaponState:
	if _current < 0 or _current >= _states.size():
		return null
	return _states[_current] as WeaponState


func _draw() -> void:
	var count: int = _states.size()
	if count == 0 or _current < 0:
		return
	var previous_rect: Rect2 = Rect2(0.0, 0.0, WHEEL_SIZE.x, SIDE_HEIGHT)
	var current_rect: Rect2 = Rect2(0.0, SIDE_HEIGHT + SLOT_GAP, WHEEL_SIZE.x, CURRENT_HEIGHT)
	var next_rect: Rect2 = Rect2(0.0, current_rect.end.y + SLOT_GAP, WHEEL_SIZE.x, SIDE_HEIGHT)
	if count > 2:
		_draw_slot(_states[posmod(_current - 1, count)] as WeaponState, previous_rect, false)
	if count > 1:
		_draw_slot(_states[posmod(_current + 1, count)] as WeaponState, next_rect, false)
	_draw_slot(_states[_current] as WeaponState, current_rect, true)


func _draw_slot(state: WeaponState, rect: Rect2, is_current: bool) -> void:
	var border: float = 3.0 if is_current else 2.0
	DoodleDraw.shape(self, DoodleDraw.rect_points(rect), UiKit.PAPER, UiKit.INK, border, 0.6, int(rect.position.y) + 7)
	var icon_width: float = CURRENT_ICON_WIDTH if is_current else SIDE_ICON_WIDTH
	_draw_icon(state.data, Vector2(rect.position.x + ICON_CENTER_X, rect.position.y + rect.size.y * 0.5), icon_width)
	var font_size: int = CURRENT_FONT_SIZE if is_current else SIDE_FONT_SIZE
	var text_color: Color = EMPTY_COLOR if state.total_ammo() <= 0 else UiKit.INK
	var font: Font = UiKit.get_font() if UiKit.get_font() != null else ThemeDB.fallback_font
	var baseline: float = rect.position.y + rect.size.y * 0.5 + float(font_size) * 0.35
	draw_string(font, Vector2(rect.position.x, baseline), _ammo_text(state), HORIZONTAL_ALIGNMENT_RIGHT,
			rect.size.x - TEXT_MARGIN, font_size, text_color)
	if not is_current:
		draw_rect(rect.grow(-1.5), Color(UiKit.PAPER, SIDE_FADE_ALPHA))


func _draw_icon(data: WeaponData, center: Vector2, max_width: float) -> void:
	var fit: float = minf(1.0, max_width / maxf(data.sprite_size.x, 1.0))
	var size: Vector2 = data.sprite_size * fit
	# Sprites are drawn from the hand; shift so the weapon is visually centered
	var origin: Vector2 = center - Vector2(size.x * 0.3, -4.0 * fit)
	DoodleShapes.draw_weapon(self, data.sprite_kind, size, origin)


func _ammo_text(state: WeaponState) -> String:
	if state.data.fire_mode == WeaponData.FireMode.THROWN:
		return "x%d" % state.total_ammo()
	if state.is_infinite() or _infinite_boost:
		return INFINITE_TEXT
	return "%d / %d" % [state.in_mag, state.reserve]
