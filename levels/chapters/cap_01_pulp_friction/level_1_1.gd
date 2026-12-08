class_name Level_1_1
extends BaseLevel
## Nivel 1-1 "Callejón del Maletín": tutorial implícito (carteles) que enseña mover,
## saltar, disparar, recoger arma, recargar y esquivar. Matón Básico, Escopetero y
## un powerup. Meta: el maletín brillante.

func _parallax_style() -> StringName:
	return &"alley"


func _build_level() -> void:
	add_ground(0.0, level_data.length_px)

	# --- Movimiento y salto ---
	add_sign(260.0, "Muévete con A / D", "Muévete con el joystick izquierdo")
	add_sign(650.0, "Salta con ESPACIO o W\n(mantén = más alto)", "Salta con el botón de salto\n(mantén = más alto)")
	add_block(Rect2(780.0, GROUND_Y - 60.0, 90.0, 60.0))
	add_coins(790.0, GROUND_Y - 90.0, 3)

	# --- Disparo ---
	add_sign(1200.0, "Apunta con el ratón y\ndispara con clic izquierdo", "Joystick derecho:\napunta y dispara")
	add_enemy(&"maton", 1600.0)
	add_coins(1500.0, GROUND_Y, 4)

	# --- Armas, recarga y plataformas ---
	add_sign(1900.0, "Recarga con R, cambia de\narma con Q", "Usa los botones de\nrecarga y cambio de arma")
	add_weapon(&"mp5", 2050.0)
	add_sign(2000.0, "¡Arma nueva!\nPásale por encima", "¡Arma nueva!\nPásale por encima")
	add_platform(2300.0, 500.0, 180.0)
	add_platform(2550.0, 400.0, 180.0)
	add_coins(2330.0, 500.0, 4)
	add_coins(2580.0, 400.0, 4)

	# --- Cobertura y primer combate serio ---
	add_block(Rect2(2950.0, GROUND_Y - 70.0, 110.0, 70.0))
	add_enemy(&"maton", 3150.0)
	add_enemy(&"maton", 3300.0)
	add_checkpoint(3450.0)

	# --- Powerup y esquiva ---
	add_powerup(&"shield", 3650.0)
	add_sign(3750.0, "Esquiva con SHIFT\n(¡eres invulnerable un instante!)", "Esquiva con el botón de dash\n(¡eres invulnerable un instante!)")
	add_enemy(&"escopetero", 4100.0)
	add_enemy(&"maton", 4300.0)
	add_coins(3950.0, GROUND_Y, 5)

	# --- Contenedores ---
	add_block(Rect2(4500.0, GROUND_Y - 90.0, 140.0, 90.0))
	add_platform(4800.0, 470.0, 200.0)
	add_enemy(&"maton", 4900.0, 470.0)
	add_enemy(&"maton", 5150.0)
	add_enemy(&"maton", 5300.0)
	add_item(&"health", 5050.0)
	add_checkpoint(5450.0)

	# --- Recta final ---
	add_item(&"ammo", 5600.0)
	add_enemy(&"escopetero", 5750.0)
	add_enemy(&"maton", 5950.0)
	add_enemy(&"maton", 6100.0)
	add_sign(6300.0, "¡Cuidado con los pinchos!", "¡Cuidado con los pinchos!")
	add_spikes(6400.0, 100.0)
	add_coins(6380.0, GROUND_Y - 60.0, 4)
	add_sign(6650.0, "¿Qué hay en el maletín?\nNadie lo sabe (ni el guionista).", "¿Qué hay en el maletín?\nNadie lo sabe (ni el guionista).")
	add_goal(6850.0, "MALETÍN")
