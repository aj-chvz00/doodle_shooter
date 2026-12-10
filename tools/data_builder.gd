@tool
extends EditorScript
## Genera los archivos .tres de res://data/ a partir de los datos por defecto
## (data/default_data.gd). Así puedes editar armas, enemigos, skins, powerups,
## vehículos y capítulos desde el Inspector de Godot.
##
## CÓMO USARLO: abre este archivo en el editor de scripts y pulsa
## Archivo -> Ejecutar (Ctrl+Mayús+X). Los .tres tienen prioridad sobre los datos
## por defecto: si borras uno, el juego vuelve a usar el valor de default_data.gd.
## Al exportar, excluye la carpeta tools/ (Exportar -> Recursos -> Excluir).
## NOTA: herramienta sin probar en el editor (no se pudo ejecutar al crearla).

const OUTPUT_DIRS: Dictionary = {
	&"weapon": "res://data/weapons/",
	&"vehicle": "res://data/vehicles/",
	&"skin": "res://data/skins/",
	&"powerup": "res://data/powerups/",
	&"enemy": "res://data/enemies/",
	&"chapter": "res://data/chapters/",
}


# Recoge lo que default_data.gd registra (imita a GameManager.register_resource)
class _Collector extends RefCounted:
	var items: Array = []

	func register_resource(kind: StringName, res: Resource) -> void:
		items.append({"kind": kind, "res": res})

	# default_data.gd looks weapons up by id to derive enemy/vehicle weapons
	func get_weapon(id: StringName) -> WeaponData:
		for entry: Dictionary in items:
			var res: Resource = entry["res"] as Resource
			if entry["kind"] == &"weapon" and res.get("id") == id:
				return res as WeaponData
		return null


func _run() -> void:
	var collector: _Collector = _Collector.new()
	var defaults: GDScript = load("res://data/default_data.gd") as GDScript
	defaults.call("populate", collector)
	var saved: int = 0
	for entry: Dictionary in collector.items:
		var res: Resource = entry["res"] as Resource
		var dir: String = String(OUTPUT_DIRS.get(entry["kind"], ""))
		if dir == "":
			continue
		var path: String = dir + String(res.get("id")) + ".tres"
		var error: Error = ResourceSaver.save(res, path)
		if error == OK:
			saved += 1
		else:
			push_warning("No se pudo guardar %s (error %d)" % [path, error])
	EditorInterface.get_resource_filesystem().scan()
	print("data_builder: %d recursos guardados en res://data/" % saved)
