class_name AirportZone
extends Object

const RescuePlaneBuilderScript = preload("res://scripts/level/rescue_plane_builder.gd")

static func build(parent: Node3D, on_boarding_reached: Callable) -> void:
	var root := Node3D.new()
	root.name = "AirportZone"
	parent.add_child(root)

	_build_runway(root)
	_build_terminals(root)
	_build_perimeter_fence(root)
	_build_gate(root)
	RescuePlaneBuilderScript.build(root, on_boarding_reached)
	_build_airport_signage(root)
	_build_runway_lights(root)
	_build_airport_skyline(root)


static func _build_airport_skyline(zone: Node3D) -> void:
	var tower_z := StreetConstants.AIRPORT_TERMINAL_Z
	for side_x in [-22.0, 22.0]:
		var tower := StreetMeshHelpers.make_emissive_box(
			Vector3(3.5, 18.0, 3.5),
			Vector3(side_x, 9.0, tower_z),
			Color(0.12, 0.14, 0.18),
			Color(0.45, 0.55, 0.75),
			0.35
		)
		tower.name = "AirportTower"
		zone.add_child(tower)

		var tower_light := OmniLight3D.new()
		tower_light.light_color = Color(0.85, 0.9, 1.0)
		tower_light.light_energy = 5.0
		tower_light.omni_range = 48.0
		tower_light.position = Vector3(side_x, 16.0, tower_z)
		tower_light.shadow_enabled = false
		zone.add_child(tower_light)

	var beacon := Label3D.new()
	beacon.name = "RunwayBeacon"
	beacon.text = "✈ RUNWAY"
	beacon.font_size = 96
	beacon.modulate = Color(1.0, 0.82, 0.35)
	beacon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	beacon.outline_size = 10
	beacon.outline_modulate = Color(0, 0, 0)
	beacon.position = Vector3(0, 12.0, StreetConstants.AIRPORT_RUNWAY_START_Z - 2.0)
	zone.add_child(beacon)


static func _build_runway(zone: Node3D) -> void:
	var z := StreetConstants.AIRPORT_RUNWAY_START_Z
	while z <= StreetConstants.AIRPORT_RUNWAY_END_Z:
		KitSpawner.spawn_prop(
			zone,
			StreetConstants.KIT_STREET_ASPHALT_9X9,
			Vector3(0, 0.02, z),
			0.0,
			Vector3(1.35, 1.0, 1.0)
		)
		z += 8.5

	var center_line_z := StreetConstants.AIRPORT_RUNWAY_START_Z
	while center_line_z < StreetConstants.AIRPORT_RUNWAY_END_Z:
		KitSpawner.spawn_prop(
			zone,
			StreetConstants.KIT_DECAL_BROKEN_LINE,
			Vector3(0, 0.04, center_line_z),
			0.0,
			Vector3(1.2, 1.0, 1.0)
		)
		center_line_z += 6.0


static func _build_terminals(zone: Node3D) -> void:
	var terminal_z := StreetConstants.AIRPORT_TERMINAL_Z
	for side_x in [-18.0, 18.0]:
		KitSpawner.spawn_prop(
			zone,
			StreetConstants.KIT_BUILDING_LARGE,
			Vector3(side_x, 0.0, terminal_z),
			90.0 if side_x < 0.0 else -90.0,
			Vector3(0.85, 0.85, 0.85)
		)
		for offset_z in [-4.0, 4.0]:
			KitSpawner.spawn_prop(
				zone,
				StreetConstants.KIT_METAL_WALL,
				Vector3(side_x * 0.72, 0.0, terminal_z + offset_z),
				90.0 if side_x < 0.0 else -90.0,
				Vector3(1.1, 1.1, 1.1)
			)


static func _build_perimeter_fence(zone: Node3D) -> void:
	var fence_z: Array[float] = [
		StreetConstants.AIRPORT_GATE_Z - 2.0,
		StreetConstants.AIRPORT_RUNWAY_START_Z,
		StreetConstants.AIRPORT_TERMINAL_Z,
	]
	for fz in fence_z:
		for side_x in [-11.0, 11.0]:
			KitSpawner.spawn_prop(
				zone,
				StreetConstants.KIT_PROP_BOLLARD,
				Vector3(side_x, 0.0, fz),
				0.0,
				Vector3(1.2, 1.2, 1.2)
			)


static func _build_gate(zone: Node3D) -> void:
	var gate_root := Node3D.new()
	gate_root.name = "AirportGate"
	gate_root.position = Vector3(0, 0, StreetConstants.AIRPORT_GATE_Z)

	var left_arm := StreetMeshHelpers.make_emissive_box(
		Vector3(0.35, 3.2, 4.5),
		Vector3(-5.5, 1.6, 0),
		Color(0.55, 0.12, 0.1),
		Color(0.9, 0.2, 0.1),
		0.35
	)
	left_arm.name = "GateArmLeft"
	gate_root.add_child(left_arm)

	var right_arm := StreetMeshHelpers.make_emissive_box(
		Vector3(0.35, 3.2, 4.5),
		Vector3(5.5, 1.6, 0),
		Color(0.55, 0.12, 0.1),
		Color(0.9, 0.2, 0.1),
		0.35
	)
	right_arm.name = "GateArmRight"
	gate_root.add_child(right_arm)

	var blocker := StaticBody3D.new()
	blocker.name = "GateBlocker"
	var blocker_mesh := MeshInstance3D.new()
	var blocker_box := BoxMesh.new()
	blocker_box.size = Vector3(10.5, 3.5, 0.6)
	blocker_mesh.mesh = blocker_box
	var blocker_mat := StandardMaterial3D.new()
	blocker_mat.albedo_color = Color(0.45, 0.1, 0.08)
	blocker_mat.emission_enabled = true
	blocker_mat.emission = Color(0.7, 0.15, 0.1)
	blocker_mat.emission_energy_multiplier = 0.25
	blocker_mesh.material_override = blocker_mat
	blocker_mesh.position = Vector3(0, 1.75, 0)
	blocker.add_child(blocker_mesh)
	var blocker_col := CollisionShape3D.new()
	var blocker_shape := BoxShape3D.new()
	blocker_shape.size = Vector3(10.5, 3.5, 0.6)
	blocker_col.shape = blocker_shape
	blocker_col.position = Vector3(0, 1.75, 0)
	blocker.add_child(blocker_col)
	gate_root.add_child(blocker)

	var gate_label := Label3D.new()
	gate_label.name = "GateLabel"
	gate_label.text = "AIRPORT GATE\nDEFEAT GUARD TO ENTER"
	gate_label.font_size = 34
	gate_label.modulate = Color(1.0, 0.45, 0.3)
	gate_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	gate_label.outline_size = 8
	gate_label.outline_modulate = Color(0, 0, 0)
	gate_label.position = Vector3(0, 4.5, 0)
	gate_root.add_child(gate_label)

	var gate_script: GDScript = load("res://scripts/airport_gate.gd") as GDScript
	gate_root.set_script(gate_script)
	zone.add_child(gate_root)


static func _build_airport_signage(zone: Node3D) -> void:
	var sign_z := StreetConstants.AIRPORT_GATE_Z - 3.0
	var sign := StreetMeshHelpers.make_emissive_box(
		Vector3(12, 0.6, 0.35),
		Vector3(0, 4.0, sign_z),
		Color(0.75, 0.06, 0.06),
		Color(1.0, 0.15, 0.05),
		0.65
	)
	sign.name = "AirportSign"
	zone.add_child(sign)

	var sign_light := SpotLight3D.new()
	sign_light.light_color = Color(1.0, 0.35, 0.15)
	sign_light.light_energy = 1.8
	sign_light.spot_range = 14.0
	sign_light.spot_angle = 28.0
	sign_light.position = Vector3(0, 6.5, sign_z + 2.0)
	sign_light.rotation_degrees = Vector3(-58, 180, 0)
	sign_light.shadow_enabled = false
	zone.add_child(sign_light)

	var label := Label3D.new()
	label.name = "AirportLabel"
	label.text = "HARVEN AIRPORT\nRUNWAY AHEAD"
	label.font_size = 46
	label.modulate = Color(0.95, 0.35, 0.2)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 8
	label.outline_modulate = Color(0, 0, 0)
	label.position = Vector3(0, 5.0, sign_z)
	zone.add_child(label)


static func _build_runway_lights(zone: Node3D) -> void:
	var z := StreetConstants.AIRPORT_RUNWAY_START_Z
	while z <= StreetConstants.AIRPORT_RUNWAY_END_Z:
		for side_x in [-6.0, 6.0]:
			var light_post := StreetMeshHelpers.make_emissive_box(
				Vector3(0.18, 0.9, 0.18),
				Vector3(side_x, 0.45, z),
				Color(0.15, 0.15, 0.18),
				Color(1.0, 0.85, 0.35),
				0.8
			)
			light_post.name = "RunwayLight"
			zone.add_child(light_post)
		z += 4.5
