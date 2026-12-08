class_name TestDummy
extends Node2D
## Muñeco de práctica: muestra el daño recibido y permite comprobar las
## resistencias (blindado = resiste balas, débil a explosiones; ignífugo = resiste
## fuego). Revive a los pocos segundos. Se sustituirá por enemigos reales (Parte 5).

const MAX_HEALTH: int = 300
const RESPAWN_DELAY: float = 2.5
const HURTBOX_SIZE: Vector2 = Vector2(36.0, 84.0)
const HURTBOX_CENTER_Y: float = -50.0
const BAR_WIDTH: float = 56.0
const BAR_Y: float = -124.0
const NAME_Y: float = -132.0
const POPUP_RISE: float = 46.0
const POPUP_TIME: float = 0.6
const POPUP_FONT_SIZE: int = 22
const BURN_POPUP_INTERVAL: float = 0.5
const OUTLINE: Color = Color(0.1, 0.1, 0.15)

var label_text: String = "Muñeco"
var resist_bullet: float = 1.0
var resist_explosion: float = 1.0
var resist_fire: float = 1.0
var tint: Color = Color(0.95, 0.85, 0.6)

var health: HealthComponent
var hurtbox: HurtboxComponent
var flash: FlashOnHitComponent

var _burn_accumulated: int = 0
var _burn_timer: float = 0.0


static func create(world_position: Vector2, name_text: String, bullet: float, explosion: float,
		fire: float, color: Color) -> TestDummy:
	var dummy: TestDummy = TestDummy.new()
	dummy.position = world_position
	dummy.label_text = name_text
	dummy.resist_bullet = bullet
	dummy.resist_explosion = explosion
	dummy.resist_fire = fire
	dummy.tint = color
	return dummy


func _ready() -> void:
	var data: EnemyData = EnemyData.new()
	data.resist_bullet = resist_bullet
	data.resist_explosion = resist_explosion
	data.resist_fire = resist_fire

	health = HealthComponent.new()
	health.setup(MAX_HEALTH)
	add_child(health)
	health.health_changed.connect(_on_health_changed)
	health.died.connect(_on_died)

	hurtbox = HurtboxComponent.new()
	hurtbox.health = health
	hurtbox.enemy_data = data
	hurtbox.collision_layer = Layers.ENEMY
	hurtbox.collision_mask = 0
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = HURTBOX_SIZE
	var collider: CollisionShape2D = CollisionShape2D.new()
	collider.shape = box
	collider.position = Vector2(0.0, HURTBOX_CENTER_Y)
	hurtbox.add_child(collider)
	add_child(hurtbox)
	hurtbox.hurt.connect(_on_hurt)
	hurtbox.burned.connect(_on_burned)

	flash = FlashOnHitComponent.new()
	flash.target = self
	add_child(flash)
	material = DoodleDraw.shared_boil_material()


func _process(delta: float) -> void:
	_burn_timer -= delta
	if _burn_accumulated > 0 and _burn_timer <= 0.0:
		_show_popup(_burn_accumulated, Color(1.0, 0.5, 0.1))
		_burn_accumulated = 0
		_burn_timer = BURN_POPUP_INTERVAL


func _on_hurt(applied: int, hitbox: HitboxComponent) -> void:
	flash.flash()
	var color: Color = Color(0.8, 0.1, 0.1)
	if hitbox.damage_type == DamageTypes.Type.EXPLOSION:
		color = Color(0.9, 0.5, 0.0)
	elif hitbox.damage_type == DamageTypes.Type.FIRE:
		color = Color(1.0, 0.5, 0.1)
	_show_popup(applied, color)


func _on_burned(applied: int) -> void:
	_burn_accumulated += applied


func _on_health_changed(_current: int, _maximum: int) -> void:
	queue_redraw()


func _on_died() -> void:
	AudioManager.play_sfx(&"death", -4.0)
	visible = false
	hurtbox.set_enabled(false)
	get_tree().create_timer(RESPAWN_DELAY).timeout.connect(_respawn)


func _respawn() -> void:
	if not is_instance_valid(self):
		return
	health.setup(MAX_HEALTH)
	hurtbox.set_enabled(true)
	visible = true
	queue_redraw()


func _show_popup(amount: int, color: Color) -> void:
	var host: Node = get_parent()
	if host == null:
		return
	var label: Label = Label.new()
	label.text = str(amount)
	label.add_theme_font_size_override("font_size", POPUP_FONT_SIZE)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 4)
	host.add_child(label)
	label.global_position = global_position + Vector2(randf_range(-14.0, 14.0), BAR_Y - 10.0)
	var tween: Tween = label.create_tween().set_parallel(true)
	tween.tween_property(label, "position:y", label.position.y - POPUP_RISE, POPUP_TIME)
	tween.tween_property(label, "modulate:a", 0.0, POPUP_TIME)
	tween.chain().tween_callback(label.queue_free)


func _draw() -> void:
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(-16.0, -4.0, 32.0, 4.0)), Color(0.6, 0.45, 0.3), OUTLINE, 2.2, 0.6, 11)
	DoodleDraw.line(self, Vector2(0.0, -4.0), Vector2(0.0, -22.0), OUTLINE, 5.0, 0.5, 12)
	DoodleDraw.shape(self, DoodleDraw.rect_points(Rect2(-18.0, -76.0, 36.0, 56.0)), tint, OUTLINE, 2.6, 1.0, 13)
	for i: int in 3:
		var radius: float = 15.0 - 5.0 * float(i)
		DoodleDraw.ellipse(self, Vector2(0.0, -48.0), Vector2(radius, radius),
				Color(0.85, 0.2, 0.2) if i % 2 == 0 else Color.WHITE, OUTLINE, 1.8, 0.5, 20 + i)
	DoodleDraw.ellipse(self, Vector2(0.0, -90.0), Vector2(12.0, 12.0), Color(0.95, 0.9, 0.75), OUTLINE, 2.4, 0.8, 30)
	# Barra de vida y nombre
	var ratio: float = health.get_ratio() if health != null else 1.0
	draw_rect(Rect2(-BAR_WIDTH * 0.5, BAR_Y, BAR_WIDTH, 7.0), Color(1.0, 1.0, 1.0, 0.8))
	draw_rect(Rect2(-BAR_WIDTH * 0.5, BAR_Y, BAR_WIDTH * ratio, 7.0), Color(0.85, 0.2, 0.2))
	draw_rect(Rect2(-BAR_WIDTH * 0.5, BAR_Y, BAR_WIDTH, 7.0), OUTLINE, false, 1.5)
	draw_string(ThemeDB.fallback_font, Vector2(-BAR_WIDTH, NAME_Y), label_text,
			HORIZONTAL_ALIGNMENT_CENTER, BAR_WIDTH * 2.0, 14, OUTLINE)
