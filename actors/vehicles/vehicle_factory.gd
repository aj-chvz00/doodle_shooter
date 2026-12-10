class_name VehicleFactory
extends RefCounted
## Creates a vehicle from its id ("jeep", "paper_plane"). The VehicleData type decides the class.
## Uso: var v := VehicleFactory.create(&"jeep"); v.position = ...; add_child(v)

static func create(vehicle_id: StringName) -> BaseVehicle:
	var data: VehicleData = GameManager.get_vehicle(vehicle_id)
	if data == null:
		push_warning("VehicleFactory: unknown vehicle '%s'" % vehicle_id)
		return null
	var vehicle: BaseVehicle = null
	match data.kind:
		VehicleData.Kind.GROUND:
			vehicle = Jeep.new()
		VehicleData.Kind.AIR:
			vehicle = PaperPlane.new()
	vehicle.setup(data)
	return vehicle
