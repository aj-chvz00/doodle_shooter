class_name CustomizationMenu
extends MenuScreen
## Personalización: elegir skin y arma inicial; lo no desbloqueado se compra con las
## monedas ganadas. Al pasar el ratón / pulsar se ve la vista previa.

const ROW_SIZE: Vector2 = Vector2(400.0, 44.0)
const LIST_HEIGHT: float = 330.0
const FEEDBACK_TIME: float = 2.0

var _coins_label: Label
var _feedback_label: Label
var _skins_box: VBoxContainer
var _weapons_box: VBoxContainer
var _preview: CustomizationPreview


func _title() -> String:
	return "PERSONALIZACIÓN"


func _populate() -> void:
	_coins_label = UiKit.make_label("", 26, Color(0.55, 0.38, 0.05))
	_coins_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(_coins_label)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.add_theme_constant_override("separation", 24)
	content.add_child(columns)

	var skins_column: VBoxContainer = VBoxContainer.new()
	skins_column.add_child(UiKit.make_label("Skin", 26, Color(0.7, 0.2, 0.15)))
	_skins_box = VBoxContainer.new()
	_skins_box.add_theme_constant_override("separation", 6)
	skins_column.add_child(_skins_box)
	_preview = CustomizationPreview.new()
	skins_column.add_child(_preview)
	columns.add_child(skins_column)

	var weapons_column: VBoxContainer = VBoxContainer.new()
	weapons_column.add_child(UiKit.make_label("Arma inicial", 26, Color(0.7, 0.2, 0.15)))
	var scroll: ScrollContainer = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(ROW_SIZE.x + 24.0, LIST_HEIGHT + 90.0)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_weapons_box = VBoxContainer.new()
	_weapons_box.add_theme_constant_override("separation", 6)
	scroll.add_child(_weapons_box)
	weapons_column.add_child(scroll)
	columns.add_child(weapons_column)

	_feedback_label = UiKit.make_label("", 20, Color(0.7, 0.1, 0.1))
	_feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(_feedback_label)
	add_back_button()
	_refresh()
	_preview.show_skin(GameManager.get_skin(SaveSystem.get_selected_skin()))
	_preview.show_weapon(GameManager.get_weapon(SaveSystem.get_starting_weapon()))


func _refresh() -> void:
	_coins_label.text = "Monedas: %d" % SaveSystem.get_coins()
	for child: Node in _skins_box.get_children():
		child.queue_free()
	for child: Node in _weapons_box.get_children():
		child.queue_free()
	var skin_list: Array[SkinData] = []
	for skin: Variant in GameManager.skins.values():
		skin_list.append(skin as SkinData)
	skin_list.sort_custom(func(a: SkinData, b: SkinData) -> bool: return a.price < b.price)
	for skin: SkinData in skin_list:
		var skin_button: Button = UiKit.make_button(_skin_text(skin), _on_skin_pressed.bind(skin), ROW_SIZE)
		skin_button.mouse_entered.connect(_preview.show_skin.bind(skin))
		_skins_box.add_child(skin_button)
	var weapon_list: Array[WeaponData] = []
	for weapon: Variant in GameManager.weapons.values():
		weapon_list.append(weapon as WeaponData)
	weapon_list.sort_custom(func(a: WeaponData, b: WeaponData) -> bool: return a.price < b.price)
	for weapon: WeaponData in weapon_list:
		var weapon_button: Button = UiKit.make_button(_weapon_text(weapon), _on_weapon_pressed.bind(weapon), ROW_SIZE)
		weapon_button.mouse_entered.connect(_preview.show_weapon.bind(weapon))
		_weapons_box.add_child(weapon_button)


func _skin_text(skin: SkinData) -> String:
	if SaveSystem.get_selected_skin() == skin.id:
		return "%s  - EQUIPADA" % skin.display_name
	if SaveSystem.is_skin_unlocked(skin.id):
		return "%s  - usar" % skin.display_name
	return "%s  - comprar (%d)" % [skin.display_name, skin.price]


func _weapon_text(weapon: WeaponData) -> String:
	if SaveSystem.get_starting_weapon() == weapon.id:
		return "%s  - INICIAL" % weapon.display_name
	if SaveSystem.is_weapon_unlocked(weapon.id) or weapon.price <= 0:
		return "%s  - usar" % weapon.display_name
	return "%s  - comprar (%d)" % [weapon.display_name, weapon.price]


func _on_skin_pressed(skin: SkinData) -> void:
	_preview.show_skin(skin)
	if not SaveSystem.is_skin_unlocked(skin.id):
		if not SaveSystem.spend_coins(skin.price):
			_show_feedback("Te faltan monedas para %s" % skin.display_name)
			return
		SaveSystem.unlock_skin(skin.id)
		AudioManager.play_sfx(&"powerup")
	SaveSystem.set_selected_skin(skin.id)
	_refresh()


func _on_weapon_pressed(weapon: WeaponData) -> void:
	_preview.show_weapon(weapon)
	if not SaveSystem.is_weapon_unlocked(weapon.id) and weapon.price > 0:
		if not SaveSystem.spend_coins(weapon.price):
			_show_feedback("Te faltan monedas para %s" % weapon.display_name)
			return
		SaveSystem.unlock_weapon(weapon.id)
		AudioManager.play_sfx(&"powerup")
	SaveSystem.set_starting_weapon(weapon.id)
	_refresh()


func _show_feedback(text: String) -> void:
	_feedback_label.text = text
	AudioManager.play_sfx(&"hurt", -6.0)
	get_tree().create_timer(FEEDBACK_TIME).timeout.connect(_clear_feedback)


func _clear_feedback() -> void:
	if is_instance_valid(_feedback_label):
		_feedback_label.text = ""
