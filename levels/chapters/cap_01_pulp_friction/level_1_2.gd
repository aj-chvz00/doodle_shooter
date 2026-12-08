class_name Level_1_2
extends BaseLevel
## Nivel 1-2 "Autopista Garabato": introduce el jeep, Francotirador, Pesado, Dron y
## Lanzagranadas, con powerups variados, fosos que se cruzan saltando (mejor en jeep)
## y un mini-jefe opcional en una plataforma elevada.

const ROAD_COLOR: Color = Color(0.72, 0.74, 0.78)
const DASH_LENGTH: float = 50.0
const DASH_GAP: float = 40.0
const MARK_OFFSET_Y: float = 34.0


# Marcas de carretera (clase interna)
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
	# Suelo con dos fosos de 170 px (se saltan a pie o en jeep)
	var segments: Array[Vector2] = [Vector2(0.0, 1900.0), Vector2(2070.0, 4300.0), Vector2(4470.0, level_data.length_px)]
	for segment: Vector2 in segments:
		add_ground(segment.x, segment.y, ROAD_COLOR)
	var marks: RoadMarks = RoadMarks.new()
	marks.segments = segments
	add_child(marks)

	# --- Jeep y primeros enemigos ---
	add_sign(330.0, "Sube al jeep con E.\nConduce con A / D y apunta con el ratón.", "Sube al jeep con el botón de vehículo.\nApunta con el joystick derecho.")
	add_vehicle(&"jeep", 520.0)
	add_enemy(&"maton", 1000.0)
	add_enemy(&"maton", 1250.0)
	add_coins(1100.0, GROUND_Y, 6)
	add_sign(1700.0, "¡Foso! Salta con el jeep\n(o a pie, tú mismo).", "¡Foso! Salta con el jeep\n(o a pie, tú mismo).")
	add_coins(1900.0, GROUND_Y - 120.0, 4, 30.0)

	# --- Tras el primer foso ---
	add_checkpoint(2250.0)
	add_enemy(&"maton", 2450.0)
	add_enemy(&"escopetero", 2700.0)
	add_platform(2850.0, 470.0, 120.0)
	add_platform(3000.0, 380.0, 280.0)
	add_enemy(&"francotirador", 3150.0, 380.0)
	add_coins(3030.0, 380.0, 6)
	add_powerup(&"damage", 3400.0)
	add_enemy(&"pesado", 3650.0)
	add_item(&"ammo", 3800.0)
	add_enemy(&"dron", 3950.0, 360.0)
	add_enemy(&"dron", 4150.0, 400.0)
	add_sign(4250.0, "Otro foso. La autopista\nno se arregla sola.", "Otro foso. La autopista\nno se arregla sola.")

	# --- Tras el segundo foso ---
	add_checkpoint(4620.0)
	add_powerup(&"slow_time", 4800.0)
	add_enemy(&"lanzagranadas", 5000.0)
	add_enemy(&"maton", 5200.0)
	add_item(&"health", 5150.0)
	add_enemy(&"dron", 5400.0, 380.0)
	add_item(&"ammo", 5450.0)
	add_sign(5650.0, "Avioneta de papel: vuela\ncon A/D, salto = subir, S = bajar.", "Avioneta de papel: vuela con\nel joystick y los botones de salto/agacharse.")
	add_vehicle(&"paper_plane", 5800.0, 520.0)
	add_powerup(&"speed_jump", 5950.0)
	add_platform(6150.0, 380.0, 240.0)
	add_enemy(&"francotirador", 6280.0, 380.0)
	add_enemy(&"lanzagranadas", 6450.0)
	add_coins(6180.0, 380.0, 5)
	add_checkpoint(6680.0)

	# --- Mini-jefe opcional en lo alto ---
	add_sign(6820.0, "Mini-jefe OPCIONAL arriba:\nCapitán Peaje. ¡Buen botín!", "Mini-jefe OPCIONAL arriba:\nCapitán Peaje. ¡Buen botín!")
	add_platform(6900.0, 500.0, 160.0)
	add_platform(7120.0, 420.0, 160.0)
	add_platform(7340.0, 340.0, 420.0)
	add_enemy(&"mini_jefe", 7560.0, 340.0)
	add_coins(7380.0, 340.0, 8)
	add_powerup(&"magnet", 7000.0, 440.0)

	# --- Recta final por la carretera ---
	add_enemy(&"kamikaze", 7900.0)
	add_enemy(&"kamikaze", 7960.0)
	add_enemy(&"kamikaze", 8100.0)
	add_enemy(&"piromano", 8300.0)
	add_item(&"health", 8400.0)
	add_enemy(&"escopetero", 8550.0)
	add_enemy(&"pesado", 8800.0)
	add_powerup(&"infinite_ammo", 8650.0)
	add_enemy(&"piromano", 9000.0)
	add_checkpoint(9100.0)
	add_sign(9300.0, "PEAJE: tarifa un maletín.\n(El nuestro brilla más.)", "PEAJE: tarifa un maletín.\n(El nuestro brilla más.)")
	add_goal(9550.0, "PEAJE")
