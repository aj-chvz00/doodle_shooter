class_name Level_1_1
extends BaseLevel
## Level 1-1 "Briefcase Alley": implicit tutorial (signs) that teaches moving,
## jumping, shooting, picking up a weapon, reloading and dodging. Basic Thug,
## Shotgunner and a powerup. Goal: the glowing briefcase.

func _parallax_style() -> StringName:
	return &"alley"


func _build_level() -> void:
	add_ground(0.0, level_data.length_px)

	# --- Movement and jumping ---
	add_sign(260.0, "Move with A / D", "Move with the left joystick")
	add_sign(650.0, "Jump with SPACE or W\n(hold = higher)", "Jump with the jump button\n(hold = higher)")
	add_block(Rect2(780.0, GROUND_Y - 60.0, 90.0, 60.0))
	add_coins(790.0, GROUND_Y - 90.0, 3)

	# --- Shooting ---
	add_sign(1200.0, "Aim with the mouse and\nshoot with left click", "Right joystick:\naim and shoot")
	add_enemy(&"thug", 1600.0)
	add_coins(1500.0, GROUND_Y, 4)

	# --- Weapons, reload and platforms ---
	add_sign(1900.0, "Reload with R, swap\nweapons with Q", "Use the reload and\nswap weapon buttons")
	add_weapon(&"mp5", 2050.0)
	add_sign(2000.0, "New weapon!\nWalk over it", "New weapon!\nWalk over it")
	add_platform(2300.0, 500.0, 180.0)
	add_platform(2550.0, 400.0, 180.0)
	add_coins(2330.0, 500.0, 4)
	add_coins(2580.0, 400.0, 4)

	# --- Cover and first serious fight ---
	add_block(Rect2(2950.0, GROUND_Y - 70.0, 110.0, 70.0))
	add_enemy(&"thug", 3150.0)
	add_enemy(&"thug", 3300.0)
	add_checkpoint(3450.0)

	# --- Powerup and dodging ---
	add_powerup(&"shield", 3650.0)
	add_sign(3750.0, "Dodge with SHIFT\n(you are invulnerable for a moment!)", "Dodge with the dash button\n(you are invulnerable for a moment!)")
	add_enemy(&"shotgunner", 4100.0)
	add_enemy(&"thug", 4300.0)
	add_coins(3950.0, GROUND_Y, 5)

	# --- Dumpsters ---
	add_block(Rect2(4500.0, GROUND_Y - 90.0, 140.0, 90.0))
	add_platform(4800.0, 470.0, 200.0)
	add_enemy(&"thug", 4900.0, 470.0)
	add_enemy(&"thug", 5150.0)
	add_enemy(&"thug", 5300.0)
	add_item(&"health", 5050.0)
	add_item(&"energy", 2400.0)
	add_item(&"energy", 5100.0)
	add_checkpoint(5450.0)

	# --- Final stretch ---
	add_item(&"ammo", 5600.0)
	add_enemy(&"shotgunner", 5750.0)
	add_enemy(&"thug", 5950.0)
	add_enemy(&"thug", 6100.0)
	add_sign(6300.0, "Watch out for the spikes!", "Watch out for the spikes!")
	add_spikes(6400.0, 100.0)
	add_coins(6380.0, GROUND_Y - 60.0, 4)
	add_sign(6650.0, "What is in the briefcase?\nNobody knows (not even the writer).", "What is in the briefcase?\nNobody knows (not even the writer).")
	add_goal(6850.0, "BRIEFCASE")
