class_name BossArena
extends Object

static func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "BossArena"
	parent.add_child(root)

	var arena_z := StreetConstants.BOSS_SPAWN_Z
	var center := Vector3(0, 0, arena_z)

	var floor_pad := StreetMeshHelpers.make_emissive_box(
		Vector3(14, 0.08, 12),
		center + Vector3(0, 0.04, 0),
		Color(0.18, 0.08, 0.08),
		Color(0.55, 0.1, 0.08),
		0.2
	)
	floor_pad.name = "ArenaFloor"
	root.add_child(floor_pad)

	for side_x in [-7.0, 7.0]:
		var pylon := StreetMeshHelpers.make_emissive_box(
			Vector3(0.5, 3.2, 0.5),
			center + Vector3(side_x, 1.6, -4.5),
			Color(0.45, 0.1, 0.1),
			Color(0.95, 0.2, 0.12),
			0.55
		)
		pylon.name = "ArenaPylon"
		root.add_child(pylon)

		var light := SpotLight3D.new()
		light.light_color = Color(1.0, 0.25, 0.15)
		light.light_energy = 2.2
		light.spot_range = 14.0
		light.spot_angle = 32.0
		light.position = center + Vector3(side_x, 5.5, -3.0)
		light.rotation_degrees = Vector3(-48, 0, 0)
		light.shadow_enabled = false
		root.add_child(light)

	for offset_z in [-5.5, 5.5]:
		KitSpawner.spawn_prop(
			root,
			StreetConstants.KIT_PROP_BOLLARD,
			center + Vector3(-6.5, 0, offset_z),
			0.0,
			Vector3(1.3, 1.3, 1.3)
		)
		KitSpawner.spawn_prop(
			root,
			StreetConstants.KIT_PROP_BOLLARD,
			center + Vector3(6.5, 0, offset_z),
			0.0,
			Vector3(1.3, 1.3, 1.3)
		)

	var title := Label3D.new()
	title.text = "BOSS ARENA\nAIRPORT GUARD"
	title.font_size = 36
	title.modulate = Color(1.0, 0.35, 0.25)
	title.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	title.outline_size = 8
	title.outline_modulate = Color(0, 0, 0)
	title.position = center + Vector3(0, 4.8, -5.0)
	root.add_child(title)

	var warning := Label3D.new()
	warning.text = "CLEAR THE GUARD TO OPEN THE GATE"
	warning.font_size = 22
	warning.modulate = Color(0.95, 0.75, 0.35)
	warning.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	warning.position = center + Vector3(0, 3.6, -5.0)
	root.add_child(warning)
