@tool
extends EditorScript
## Generates the .tres files in res://data/ from the default data
## (data/default_data.gd). This lets you edit weapons, enemies, skins, powerups,
## vehicles and chapters from the Godot Inspector.
##
## HOW TO USE: open this file in the script editor and press
## File -> Run (Ctrl+Shift+X). The .tres files take priority over the default
## data: if you delete one, the game falls back to the value in default_data.gd.
## When exporting, exclude the tools/ folder (Export -> Resources -> Exclude).
## NOTE: untested in the editor (it could not be run when it was created).

const OUTPUT_DIRS: Dictionary = {
	&"weapon": "res://data/weapons/",
	&"vehicle": "res://data/vehicles/",
	&"skin": "res://data/skins/",
	&"powerup": "res://data/powerups/",
	&"enemy": "res://data/enemies/",
	&"chapter": "res://data/chapters/",
}


# Collects what default_data.gd registers (mimics GameManager.register_resource)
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
			push_warning("Could not save %s (error %d)" % [path, error])
	EditorInterface.get_resource_filesystem().scan()
	print("data_builder: %d resources saved in res://data/" % saved)
