class_name DiagnosticsMenu
extends MenuScreen
## Pantalla de diagnóstico (solo compilaciones de depuración): plataforma, datos
## cargados y resultado de la autoprueba de main.gd.

var _tests_text: String = ""


static func create(tests_text: String) -> DiagnosticsMenu:
	var menu: DiagnosticsMenu = DiagnosticsMenu.new()
	menu._tests_text = tests_text
	return menu


func _title() -> String:
	return "DIAGNÓSTICO"


func _populate() -> void:
	var info: String = "Sistema: %s | Móvil: %s | Táctil: %s | Salir: %s\nMonedas: %d | Skins: %d | Armas: %d | Enemigos: %d | Powerups: %d | Vehículos: %d" % [
		OS.get_name(), GameManager.is_mobile(), GameManager.touch_controls_enabled(), GameManager.can_quit(),
		SaveSystem.get_coins(), GameManager.skins.size(), GameManager.weapons.size(), GameManager.enemies.size(),
		GameManager.powerups.size(), GameManager.vehicles.size()]
	content.add_child(UiKit.make_label(info, 16))
	content.add_child(UiKit.make_label(_tests_text, 16, Color(0.05, 0.35, 0.1)))
	content.add_child(UiKit.make_button("Probar sonido", _play_test_sound, Vector2(260.0, 44.0)))
	add_back_button()


func _play_test_sound() -> void:
	AudioManager.play_sfx(&"explosion")
	AudioManager.play_sfx(&"coin", 0.0, 1.0, 0.1)
