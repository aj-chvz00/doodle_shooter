class_name VehicleFactory
extends RefCounted
## Crea un vehículo por id ("jeep", "paper_plane"). El tipo de VehicleData decide la clase.
## Uso: var v := VehicleFactory.create(&"jeep"); v.position = ...; add_child(v)

static func create(vehicle_id: StringName) -> BaseVehicle:
	var data: VehicleData = GameManager.get_vehicle(vehicle_id)
	if data == null:
		push_warning("VehicleFactory: vehículo desconocido '%s'" % vehicle_id)
		return null
	var vehicle: BaseVehicle = null
	match data.kind:
		VehicleData.Kind.GROUND:
			vehicle = Jeep.new()
		VehicleData.Kind.AIR:
			vehicle = PaperPlane.new()
	vehicle.setup(data)
	return vehicle
