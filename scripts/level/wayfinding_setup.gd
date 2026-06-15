class_name WayfindingSetup
extends Object

const SIGN_COLOR := Color(0.08, 0.35, 0.55)
const SIGN_EMISSION := Color(0.15, 0.65, 0.95)
const AIRPORT_TEXT_COLOR := Color(0.35, 0.95, 1.0)
const BLOCKED_TEXT_COLOR := Color(1.0, 0.45, 0.35)

static func build(parent: Node3D) -> void:
	_add_spawn_signs(parent)
	_add_mid_street_signs(parent)
	_add_highway_signs(parent)
	_add_t_intersection_signs(parent)
	_add_ground_arrows(parent)


static func _add_spawn_signs(parent: Node3D) -> void:
	var dist_m := int(StreetConstants.AIRPORT_Z - StreetConstants.PLAYER_START_Z)
	_place_sign(
		parent,
		"AIRPORT → %dm\nKEEP GOING STRAIGHT" % dist_m,
		Vector3(-5.5, 0, StreetConstants.PLAYER_START_Z + 4.0),
		32,
		AIRPORT_TEXT_COLOR,
		true
	)
	_place_sign(
		parent,
		"LAST PLANE\nNORTH ↑",
		Vector3(5.5, 0, StreetConstants.PLAYER_START_Z + 10.0),
		28,
		AIRPORT_TEXT_COLOR,
		false
	)


static func _add_mid_street_signs(parent: Node3D) -> void:
	_place_sign(
		parent,
		"AIRPORT AHEAD\nSTAY ON MAIN ROAD",
		Vector3(-5.5, 0, 12.0),
		30,
		AIRPORT_TEXT_COLOR,
		true
	)
	_place_sign(
		parent,
		"CAR & KEYS\nNEARBY",
		Vector3(6.0, 0, 8.0),
		22,
		Color(0.9, 0.85, 0.5),
		false
	)


static func _add_highway_signs(parent: Node3D) -> void:
	var checkpoint_z := StreetConstants.T_INTERSECTION_Z + 22.0
	while checkpoint_z < StreetConstants.BOSS_SPAWN_Z - 10.0:
		var remaining := int(StreetConstants.AIRPORT_Z - checkpoint_z)
		_place_sign(
			parent,
			"AIRPORT → %dm\nKEEP GOING NORTH" % remaining,
			Vector3(-5.5, 0, checkpoint_z),
			26,
			AIRPORT_TEXT_COLOR,
			checkpoint_z == StreetConstants.T_INTERSECTION_Z + 22.0
		)
		checkpoint_z += 34.0


static func _add_t_intersection_signs(parent: Node3D) -> void:
	var t_z := StreetConstants.T_INTERSECTION_Z

	# Main road — continue north toward airport
	_place_sign(
		parent,
		"▲ AIRPORT RUNWAY\nSTRAIGHT AHEAD",
		Vector3(-5.5, 0, t_z + 5.0),
		40,
		AIRPORT_TEXT_COLOR,
		true
	)
	var main_post := StreetMeshHelpers.make_emissive_box(
		Vector3(0.35, 2.8, 0.35),
		Vector3(-4.0, 1.4, t_z + 4.0),
		SIGN_COLOR,
		SIGN_EMISSION,
		0.5,
		false
	)
	main_post.name = "Wayfinding_MainPost"
	parent.add_child(main_post)

	# Side road — dead end warning
	_place_sign(
		parent,
		"✕ NOT AIRPORT\nROAD BLOCKED →",
		Vector3(14.0, 0, t_z),
		34,
		BLOCKED_TEXT_COLOR,
		true
	)
	_place_sign(
		parent,
		"WRONG WAY",
		Vector3(22.0, 0, t_z),
		26,
		BLOCKED_TEXT_COLOR,
		false
	)
	var block_post := StreetMeshHelpers.make_emissive_box(
		Vector3(0.35, 2.4, 0.35),
		Vector3(13.0, 1.2, t_z),
		Color(0.45, 0.12, 0.1),
		Color(0.9, 0.2, 0.1),
		0.45,
		false
	)
	block_post.name = "Wayfinding_BlockPost"
	parent.add_child(block_post)

	# Boss / gate hint before airport
	_place_sign(
		parent,
		"AIRPORT GATE AHEAD\nDEFEAT THE GUARD",
		Vector3(-5.5, 0, StreetConstants.BOSS_SPAWN_Z - 4.0),
		30,
		Color(1.0, 0.55, 0.25),
		true
	)


static func _add_ground_arrows(parent: Node3D) -> void:
	var arrow_z := StreetConstants.PLAYER_START_Z + 7.0
	while arrow_z < StreetConstants.BOSS_SPAWN_Z - 6.0:
		KitSpawner.spawn_prop(
			parent,
			StreetConstants.KIT_DECAL_ARROW_STRAIGHT,
			Vector3(0, 0.03, arrow_z),
			0.0,
			Vector3.ONE
		)
		arrow_z += 14.0


static func _place_sign(
	parent: Node3D,
	text: String,
	ground_pos: Vector3,
	font_size: int,
	text_color: Color,
	with_post: bool
) -> void:
	if with_post:
		var post := StreetMeshHelpers.make_emissive_box(
			Vector3(0.3, 2.2, 0.3),
			ground_pos + Vector3(0, 1.1, 0),
			SIGN_COLOR,
			SIGN_EMISSION,
			0.4,
			false
		)
		post.name = "WayfindingPost"
		parent.add_child(post)

	var label := Label3D.new()
	label.text = text
	label.font_size = font_size
	label.modulate = text_color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 10
	label.outline_modulate = Color(0, 0, 0)
	label.position = ground_pos + Vector3(0, 2.6 if with_post else 2.0, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(label)

	if with_post:
		var board := StreetMeshHelpers.make_emissive_box(
			Vector3(2.8, 1.1, 0.08),
			ground_pos + Vector3(0, 2.5, 0),
			SIGN_COLOR,
			SIGN_EMISSION,
			0.25,
			false
		)
		board.name = "WayfindingBoard"
		parent.add_child(board)
