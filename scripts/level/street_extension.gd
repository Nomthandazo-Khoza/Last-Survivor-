class_name StreetExtension
extends Object

static func build_t_intersection(parent: Node3D) -> void:
	KitSpawner.spawn_prop(
		parent,
		StreetConstants.KIT_T_INTERSECTION,
		Vector3(0, 0.02, StreetConstants.T_INTERSECTION_Z),
		0.0,
		Vector3.ONE
	)

	# Side branch sidewalks (+X arm of the T)
	var side_z := StreetConstants.T_INTERSECTION_Z
	for side_x in [12.0, 18.0, 24.0]:
		KitSpawner.spawn_prop(
			parent,
			StreetConstants.KIT_SIDEWALK_3M,
			Vector3(side_x, 0.05, side_z),
			90.0,
			Vector3.ONE
		)

	# Dead-end barrier on the side street
	KitSpawner.spawn_prop(
		parent,
		StreetConstants.KIT_PROP_BOLLARD,
		Vector3(28.0, 0, side_z),
		90.0,
		Vector3.ONE
	)

	var side_label := Label3D.new()
	side_label.text = "✕ DEAD END"
	side_label.font_size = 30
	side_label.modulate = Color(1.0, 0.4, 0.35)
	side_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	side_label.outline_size = 8
	side_label.outline_modulate = Color(0, 0, 0)
	side_label.position = Vector3(26.0, 2.5, side_z)
	parent.add_child(side_label)
