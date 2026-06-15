class_name StreetLayout
extends Object

static func build_ground(parent: Node3D) -> void:
	var ground := StreetMeshHelpers.make_box(
		Vector3(StreetConstants.GROUND_WIDTH, StreetConstants.GROUND_THICKNESS, StreetConstants.STREET_LENGTH),
		Vector3(0, StreetConstants.GROUND_Y, 0),
		Color(0.20, 0.20, 0.22)
	)
	ground.name = "Ground"
	parent.add_child(ground)


static func build_road_barriers(parent: Node3D) -> void:
	var z_start := StreetConstants.PLAYER_START_Z - 8.0
	var z_end := StreetConstants.AIRPORT_Z + 18.0
	var segment_len := 48.0
	var z := z_start
	while z < z_end:
		var seg_end := minf(z + segment_len, z_end)
		var center_z := (z + seg_end) * 0.5
		var length := seg_end - z
		for side_sign: float in [-1.0, 1.0]:
			var barrier := StaticBody3D.new()
			barrier.name = "RoadBarrier"
			barrier.collision_layer = StreetConstants.WORLD_COLLISION_LAYER
			barrier.collision_mask = 0
			barrier.position = Vector3(StreetConstants.ROAD_BARRIER_X * side_sign, 2.4, center_z)
			var col := CollisionShape3D.new()
			var shape := BoxShape3D.new()
			shape.size = Vector3(0.65, 5.0, length)
			col.shape = shape
			barrier.add_child(col)
			parent.add_child(barrier)
		z += segment_len


static func build_road_surface(parent: Node3D) -> void:
	var road := StreetMeshHelpers.make_box(
		Vector3(StreetConstants.ROAD_STRIP_WIDTH, 0.1, StreetConstants.STREET_LENGTH),
		Vector3(0, 0.01, 0),
		Color(0.25, 0.25, 0.27)
	)
	road.name = "RoadSurface"
	parent.add_child(road)

	var half_len := StreetConstants.STREET_LENGTH * 0.5
	var z := -half_len + 3.0
	while z < half_len - 1.0:
		KitSpawner.spawn_prop(parent, StreetConstants.KIT_DECAL_BROKEN_LINE, Vector3(0, 0.02, z), 0.0, Vector3.ONE)
		z += 6.0

	var sidewalk_z := -half_len + 1.5
	while sidewalk_z < half_len - 1.0:
		for side_x in [-StreetConstants.PAVEMENT_X, StreetConstants.PAVEMENT_X]:
			KitSpawner.spawn_prop(
				parent,
				StreetConstants.KIT_SIDEWALK_3M,
				Vector3(side_x, 0.05, sidewalk_z),
				0.0,
				Vector3.ONE
			)
		sidewalk_z += 3.0

	var mh_z := StreetConstants.PLAYER_START_Z + 5.0
	while mh_z < StreetConstants.BOSS_SPAWN_Z - 8.0:
		KitSpawner.spawn_prop(
			parent,
			StreetConstants.KIT_PROP_MANHOLE,
			Vector3(2.5, 0.03, mh_z),
			90.0,
			Vector3.ONE
		)
		mh_z += 24.0


static func build_end_walls(parent: Node3D) -> void:
	# Invisible far boundary — a visible wall sat 9m past the runway and looked like a blank dead end.
	var wall_far := StaticBody3D.new()
	wall_far.name = "LevelEndWall_Far"
	wall_far.collision_layer = StreetConstants.WORLD_COLLISION_LAYER
	wall_far.collision_mask = 0
	wall_far.position = Vector3(0, 4, StreetConstants.LEVEL_END_FAR_Z)
	var far_col := CollisionShape3D.new()
	var far_shape := BoxShape3D.new()
	far_shape.size = Vector3(StreetConstants.GROUND_WIDTH, 8, 1.0)
	far_col.shape = far_shape
	wall_far.add_child(far_col)
	parent.add_child(wall_far)
	var wall_near := StreetMeshHelpers.make_box(
		Vector3(StreetConstants.GROUND_WIDTH, 16, 1.5),
		Vector3(0, 8, StreetConstants.LEVEL_END_NEAR_Z),
		Color(0.18, 0.16, 0.15)
	)
	wall_near.name = "LevelEndWall_Near"
	parent.add_child(wall_near)


static func build_street_props(parent: Node3D) -> void:
	var bpos: Array[Vector3] = []
	var bz := StreetConstants.PLAYER_START_Z + 13.0
	while bz < StreetConstants.BOSS_SPAWN_Z - 6.0:
		bpos.append(Vector3(-5.0 if int(bz) % 28 < 14 else 5.0, 0.0, bz))
		bz += 18.0
	for bp in bpos:
		if not KitSpawner.spawn_prop(parent, StreetConstants.KIT_PROP_BOLLARD, bp, randf_range(-8.0, 8.0), Vector3.ONE):
			parent.add_child(StreetMeshHelpers.make_box(
				Vector3(0.55, 0.85, 0.55),
				bp,
				Color(0.12, 0.08, 0.06)
			))


static func build_abandoned_cars(parent: Node3D) -> void:
	var cpos: Array[Vector3] = []
	var crots: Array[float] = []
	var cz := StreetConstants.PLAYER_START_Z + 9.0
	var rot_idx := 0
	while cz < StreetConstants.BOSS_SPAWN_Z - 12.0:
		var side_x := -5.8 if rot_idx % 2 == 0 else 5.8
		cpos.append(Vector3(side_x, 0.4, cz))
		crots.append([15.0, -20.0, 10.0, -12.0, 18.0, -8.0][rot_idx % 6])
		cz += 22.0
		rot_idx += 1
	for i in cpos.size():
		var car := StreetMeshHelpers.make_box(
			Vector3(2.0, 0.8, 4.2),
			cpos[i],
			Color(0.15, 0.14, 0.16)
		)
		car.rotation_degrees.y = crots[i]
		parent.add_child(car)
		var roof := StreetMeshHelpers.make_box(
			Vector3(1.7, 0.55, 2.2),
			cpos[i] + Vector3(0, 0.65, 0),
			Color(0.13, 0.12, 0.14)
		)
		roof.rotation_degrees.y = crots[i]
		parent.add_child(roof)
