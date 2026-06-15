class_name BuildingSpawner
extends Object

static func build_street_buildings(parent: Node3D) -> void:
	var building_scale := Vector3(0.78, 1.0, 0.78)
	var fallback_size := Vector3(
		maxf(StreetConstants.BUILDING_WIDTH_MIN, 10.0),
		maxf(StreetConstants.BUILDING_HEIGHT_MIN, 10.0),
		maxf(StreetConstants.BUILDING_DEPTH_MIN, 10.0)
	)

	for i in StreetConstants.BUILDING_Z_POSITIONS.size():
		var model_path: String = StreetConstants.BUILDING_KIT_PATHS[
			i % StreetConstants.BUILDING_KIT_PATHS.size()
		]
		var z: float = StreetConstants.BUILDING_Z_POSITIONS[i]
		if not KitSpawner.spawn_building(
			parent, model_path, StreetConstants.LEFT_BUILDING_ROW_X, z, 0.0, building_scale
		):
			KitSpawner.spawn_fallback_building(
				parent, StreetConstants.LEFT_BUILDING_ROW_X, z, fallback_size
			)
		if not KitSpawner.spawn_building(
			parent, model_path, StreetConstants.RIGHT_BUILDING_ROW_X, z, 180.0, building_scale
		):
			KitSpawner.spawn_fallback_building(
				parent, StreetConstants.RIGHT_BUILDING_ROW_X, z, fallback_size
			)
