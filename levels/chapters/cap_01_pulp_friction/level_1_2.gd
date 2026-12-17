class_name Level_1_2
extends BaseLevel
## Level 1-2 "Doodle Highway": introduces the jeep, Sniper, Heavy, Drone and
## Grenadier, with assorted powerups, pits crossed by jumping (best in the jeep)
## and an optional mini-boss on a raised platform.

const ROAD_COLOR: Color = Color(0.72, 0.74, 0.78)
const DASH_LENGTH: float = 50.0
const DASH_GAP: float = 40.0
const MARK_OFFSET_Y: float = 34.0


# Road markings (inner class)
class RoadMarks extends Node2D:
	var segments: Array[Vector2] = []

	func _draw() -> void:
		for segment: Vector2 in segments:
			var x: float = segment.x + 20.0
			while x + Level_1_2.DASH_LENGTH < segment.y - 20.0:
				var mark_y: float = BaseLevel.GROUND_Y + Level_1_2.MARK_OFFSET_Y
				DoodleDraw.line(self, Vector2(x, mark_y), Vector2(x + Level_1_2.DASH_LENGTH, mark_y),
						Color(1.0, 1.0, 1.0, 0.9), 5.0, 0.8, int(x))
				x += Level_1_2.DASH_LENGTH + Level_1_2.DASH_GAP


func _parallax_style() -> StringName:
	return &"highway"


func _build_level() -> void:
	# Ground with two 170 px pits (jumpable on foot or in the jeep)
	var segments: Array[Vector2] = [Vector2(0.0, 1900.0), Vector2(2070.0, 4300.0), Vector2(4470.0, level_data.length_px)]
	for segment: Vector2 in segments:
		add_ground(segment.x, segment.y, ROAD_COLOR)
	var marks: RoadMarks = RoadMarks.new()
	marks.segments = segments
	add_child(marks)

	# --- Jeep and first enemies ---
	add_sign(330.0, "Get in the jeep with E.\nDrive with A / D and aim with the mouse.", "Get in the jeep with the vehicle button.\nAim with the right joystick.")
	add_vehicle(&"jeep", 520.0)
	add_enemy(&"thug", 1000.0)
	add_enemy(&"thug", 1250.0)
	add_coins(1100.0, GROUND_Y, 6)
	add_sign(1700.0, "Pit! Jump it in the jeep\n(or on foot, you do you).", "Pit! Jump it in the jeep\n(or on foot, you do you).")
	add_coins(1900.0, GROUND_Y - 120.0, 4, 30.0)

	# --- After the first pit ---
	add_checkpoint(2250.0)
	add_enemy(&"thug", 2450.0)
	add_enemy(&"shotgunner", 2700.0)
	add_platform(2850.0, 470.0, 120.0)
	add_platform(3000.0, 380.0, 280.0)
	add_enemy(&"sniper", 3150.0, 380.0)
	add_coins(3030.0, 380.0, 6)
	add_powerup(&"damage", 3400.0)
	add_enemy(&"heavy", 3650.0)
	add_item(&"ammo", 3800.0)
	add_enemy(&"drone", 3950.0, 360.0)
	add_enemy(&"drone", 4150.0, 400.0)
	add_sign(4250.0, "Another pit. The highway\ndoes not fix itself.", "Another pit. The highway\ndoes not fix itself.")

	# --- After the second pit ---
	add_checkpoint(4620.0)
	add_powerup(&"slow_time", 4800.0)
	add_enemy(&"grenadier", 5000.0)
	add_enemy(&"thug", 5200.0)
	add_item(&"health", 5150.0)
	add_item(&"energy", 1500.0)
	add_item(&"energy", 5250.0)
	add_item(&"energy", 8450.0)
	add_enemy(&"drone", 5400.0, 380.0)
	add_item(&"ammo", 5450.0)
	add_sign(5650.0, "Paper plane: fly\nwith A/D, jump = up, S = down.", "Paper plane: fly with\nthe joystick and the jump/crouch buttons.")
	add_vehicle(&"paper_plane", 5800.0, 520.0)
	add_powerup(&"speed_jump", 5950.0)
	add_platform(6150.0, 380.0, 240.0)
	add_enemy(&"sniper", 6280.0, 380.0)
	add_enemy(&"grenadier", 6450.0)
	add_coins(6180.0, 380.0, 5)
	add_checkpoint(6680.0)

	# --- Optional mini-boss up high ---
	add_sign(6820.0, "OPTIONAL mini-boss above:\nCaptain Toll. Great loot!", "OPTIONAL mini-boss above:\nCaptain Toll. Great loot!")
	add_platform(6900.0, 500.0, 160.0)
	add_platform(7120.0, 420.0, 160.0)
	add_platform(7340.0, 340.0, 420.0)
	add_enemy(&"mini_boss", 7560.0, 340.0)
	add_coins(7380.0, 340.0, 8)
	add_powerup(&"magnet", 7000.0, 440.0)

	# --- Final stretch down the road ---
	add_enemy(&"kamikaze", 7900.0)
	add_enemy(&"kamikaze", 7960.0)
	add_enemy(&"kamikaze", 8100.0)
	add_enemy(&"pyromaniac", 8300.0)
	add_item(&"health", 8400.0)
	add_enemy(&"shotgunner", 8550.0)
	add_enemy(&"heavy", 8800.0)
	add_powerup(&"infinite_ammo", 8650.0)
	add_enemy(&"pyromaniac", 9000.0)
	add_checkpoint(9100.0)
	add_sign(9300.0, "TOLL: fee is one briefcase.\n(Ours glows brighter.)", "TOLL: fee is one briefcase.\n(Ours glows brighter.)")
	add_goal(9550.0, "TOLL")
