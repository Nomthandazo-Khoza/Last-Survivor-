class_name AirportApproachLane
extends Object

const ROAD_ASPHALT := Color(0.20, 0.20, 0.22)
const GRASS_PRIMARY := Color(0.11, 0.38, 0.14)
const GRASS_DARK := Color(0.09, 0.30, 0.11)


static func build(parent: Node3D) -> void:
	var start_z := StreetConstants.AIRPORT_APPROACH_START_Z
	var end_z := StreetConstants.AIRPORT_APPROACH_END_Z
	var length := end_z - start_z
	var center_z := start_z + length * 0.5

	var lane_root := Node3D.new()
	lane_root.name = "AirportApproachLane"
	parent.add_child(lane_root)

	_build_grass_shoulders(lane_root, start_z, end_z, length, center_z)
	_build_road_lane(lane_root, start_z, end_z, length, center_z)
	_build_lane_markings(parent, start_z, end_z)
	_add_approach_sign(lane_root, start_z)


static func _build_grass_shoulders(
	root: Node3D,
	start_z: float,
	end_z: float,
	length: float,
	center_z: float
) -> void:
	var road_half := StreetConstants.ROAD_STRIP_WIDTH * 0.5
	var grass_half := StreetConstants.GRASS_STRIP_WIDTH * 0.5
	var grass_center_x := road_half + grass_half
	var grass_y := 0.018

	for side_sign: float in [-1.0, 1.0]:
		var grass := StreetMeshHelpers.make_box(
			Vector3(StreetConstants.GRASS_STRIP_WIDTH, 0.08, length),
			Vector3(grass_center_x * side_sign, grass_y, center_z),
			GRASS_PRIMARY
		)
		grass.name = "GrassShoulder_%s" % ("L" if side_sign < 0.0 else "R")
		root.add_child(grass)

		# Subtle darker patches so grass reads clearly beside asphalt.
		var patch_count := maxi(1, int(ceil(length / 5.0)))
		for i in patch_count:
			var t: float = float(i) / float(maxi(patch_count - 1, 1))
			var patch_z: float = lerpf(start_z + 2.0, end_z - 2.0, t)
			var patch_x: float = grass_center_x * side_sign + randf_range(-1.2, 1.2)
			var patch := StreetMeshHelpers.make_box(
				Vector3(randf_range(2.5, 4.0), 0.06, randf_range(2.0, 3.5)),
				Vector3(patch_x, grass_y + 0.01, patch_z),
				GRASS_DARK
			)
			patch.name = "GrassPatch"
			root.add_child(patch)


static func _build_road_lane(
	root: Node3D,
	start_z: float,
	end_z: float,
	length: float,
	center_z: float
) -> void:
	var road := StreetMeshHelpers.make_box(
		Vector3(StreetConstants.ROAD_STRIP_WIDTH, 0.14, length),
		Vector3(0, 0.035, center_z),
		ROAD_ASPHALT
	)
	road.name = "ApproachRoadSurface"
	root.add_child(road)

	var tile_z := start_z + 4.0
	while tile_z < end_z - 2.0:
		KitSpawner.spawn_prop(
			root,
			StreetConstants.KIT_STREET_ASPHALT_9X9,
			Vector3(0, 0.06, tile_z),
			0.0,
			Vector3(1.35, 1.0, 1.0)
		)
		tile_z += 8.5


static func _build_lane_markings(parent: Node3D, start_z: float, end_z: float) -> void:
	var line_z := start_z + 2.5
	while line_z < end_z - 1.5:
		KitSpawner.spawn_prop(
			parent,
			StreetConstants.KIT_DECAL_BROKEN_LINE,
			Vector3(0, 0.05, line_z),
			0.0,
			Vector3.ONE
		)
		line_z += 5.5

	var arrow_z := start_z + 6.0
	while arrow_z < end_z - 4.0:
		KitSpawner.spawn_prop(
			parent,
			StreetConstants.KIT_DECAL_ARROW_STRAIGHT,
			Vector3(0, 0.05, arrow_z),
			0.0,
			Vector3(1.1, 1.0, 1.1)
		)
		arrow_z += 8.0


static func _add_approach_sign(root: Node3D, start_z: float) -> void:
	var sign := Label3D.new()
	sign.name = "ApproachLaneSign"
	sign.text = "▲ AIRPORT LANE\nKEEP STRAIGHT"
	sign.font_size = 34
	sign.modulate = Color(0.35, 0.95, 1.0)
	sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign.outline_size = 8
	sign.outline_modulate = Color(0, 0, 0)
	sign.position = Vector3(-5.5, 2.8, start_z + 3.5)
	root.add_child(sign)
