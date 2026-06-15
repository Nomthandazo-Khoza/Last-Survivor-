class_name RescuePlaneBuilder
extends Object

const OLIVE := Color(0.36, 0.40, 0.26)
const OLIVE_DARK := Color(0.26, 0.30, 0.18)
const OLIVE_WING := Color(0.32, 0.36, 0.22)
const RUBBER := Color(0.08, 0.08, 0.09)
const GLASS := Color(0.52, 0.58, 0.54, 0.42)
const ROUNDEL_RED := Color(0.78, 0.14, 0.12)
const NOSE_SHIELD := Color(0.72, 0.12, 0.10)
const CATALINA_GLB := "res://addons/godot_aerodynamic_physics/demo/aircraft_examples/catalina/catalina.glb"


static func build(parent: Node3D, on_boarding_reached: Callable) -> void:
	var plane_root := Node3D.new()
	plane_root.name = "RescuePlane"
	plane_root.position = Vector3(0, 0, StreetConstants.AIRPORT_PLANE_Z)
	plane_root.add_to_group("rescue_plane")
	parent.add_child(plane_root)

	if _add_addon_plane_model(plane_root):
		_add_boarding_extras(plane_root, on_boarding_reached)
		return

	var body_mat := _make_olive_mat(OLIVE, 0.82)
	var dark_mat := _make_olive_mat(OLIVE_DARK, 0.9)
	var wing_mat := _make_olive_mat(OLIVE_WING, 0.88)
	var glass_mat := _make_glass_mat()

	# Main fuselage — long military transport body.
	_add_box(plane_root, Vector3(2.1, 2.6, 11.5), Vector3(0, 2.35, 0.2), body_mat)
	_add_box(plane_root, Vector3(1.7, 2.0, 2.4), Vector3(0, 2.15, -6.4), body_mat)
	_add_box(plane_root, Vector3(1.4, 1.8, 2.0), Vector3(0, 2.05, 5.8), body_mat)

	# High-mounted straight wings.
	_add_box(plane_root, Vector3(15.5, 0.32, 2.6), Vector3(0, 3.05, 0.4), wing_mat)
	_add_box(plane_root, Vector3(2.2, 0.55, 1.4), Vector3(0, 3.05, 0.4), wing_mat)

	# Twin underwing engine nacelles.
	for side_x: float in [-4.2, 4.2]:
		_add_engine_pod(plane_root, Vector3(side_x, 1.55, 0.2), dark_mat, body_mat)

	# Front bubble cockpit canopy.
	_add_box(plane_root, Vector3(1.45, 0.95, 1.7), Vector3(0, 3.35, -4.8), glass_mat)
	_add_box(plane_root, Vector3(1.2, 0.35, 1.2), Vector3(0, 3.85, -4.75), dark_mat)

	# Dorsal gunner / observer bubble behind the wings.
	_add_box(plane_root, Vector3(0.95, 0.75, 1.1), Vector3(0, 3.55, 1.6), glass_mat)
	_add_box(plane_root, Vector3(0.7, 0.25, 0.7), Vector3(0, 3.95, 1.6), dark_mat)

	# Tail fin with "13" marking.
	_add_box(plane_root, Vector3(0.28, 3.4, 1.8), Vector3(0, 4.2, 5.4), body_mat)
	_add_box(plane_root, Vector3(4.8, 0.22, 1.5), Vector3(0, 3.35, 5.2), wing_mat)

	var tail_number := Label3D.new()
	tail_number.name = "TailNumber"
	tail_number.text = "13"
	tail_number.font_size = 72
	tail_number.modulate = Color(0.08, 0.08, 0.1)
	tail_number.position = Vector3(0, 5.8, 5.55)
	tail_number.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plane_root.add_child(tail_number)

	# Side roundel and nose shield art.
	_add_roundel(plane_root, Vector3(-1.12, 2.55, -0.8))
	_add_roundel(plane_root, Vector3(1.12, 2.55, -0.8))
	_add_nose_shield(plane_root, Vector3(-1.05, 2.35, -5.9))
	_add_nose_shield(plane_root, Vector3(1.05, 2.35, -5.9))

	# Rugged tricycle landing gear with oversized tires.
	_add_landing_gear(plane_root, Vector3(0, 0.55, -4.6), 0.62)
	_add_landing_gear(plane_root, Vector3(-2.8, 0.55, 1.0), 0.78)
	_add_landing_gear(plane_root, Vector3(2.8, 0.55, 1.0), 0.78)

	# Antenna wire from cockpit to tail.
	var antenna := MeshInstance3D.new()
	antenna.name = "AntennaWire"
	var antenna_mesh := CylinderMesh.new()
	antenna_mesh.top_radius = 0.012
	antenna_mesh.bottom_radius = 0.012
	antenna_mesh.height = 10.5
	antenna.mesh = antenna_mesh
	var wire_mat := StandardMaterial3D.new()
	wire_mat.albedo_color = Color(0.12, 0.12, 0.12)
	wire_mat.metallic = 0.6
	wire_mat.roughness = 0.4
	antenna.material_override = wire_mat
	antenna.position = Vector3(0.15, 4.55, 0.2)
	antenna.rotation_degrees = Vector3(0, 0, 68)
	plane_root.add_child(antenna)

	_add_boarding_extras(plane_root, on_boarding_reached)


static func _add_addon_plane_model(plane_root: Node3D) -> bool:
	if not ResourceLoader.exists(CATALINA_GLB):
		return false
	var scene: PackedScene = load(CATALINA_GLB) as PackedScene
	if scene == null:
		return false
	var model := scene.instantiate() as Node3D
	if model == null:
		return false
	model.name = "CatalinaModel"
	model.scale = Vector3(2.2, 2.2, 2.2)
	model.rotation_degrees = Vector3(0, 180, 0)
	model.position = Vector3(0, 0.35, 0)
	plane_root.add_child(model)
	return true


static func _add_boarding_extras(plane_root: Node3D, on_boarding_reached: Callable) -> void:
	var door := StreetMeshHelpers.make_emissive_box(
		Vector3(0.12, 1.7, 1.0),
		Vector3(-2.2, 2.2, -3.5),
		Color(0.12, 0.14, 0.10),
		Color(1.0, 0.72, 0.32),
		0.4,
		false
	)
	door.name = "PlaneDoor"
	plane_root.add_child(door)

	var cabin_light := OmniLight3D.new()
	cabin_light.name = "CabinLight"
	cabin_light.light_color = Color(1.0, 0.82, 0.5)
	cabin_light.light_energy = 3.0
	cabin_light.omni_range = 16.0
	cabin_light.position = Vector3(0, 3.0, -2.0)
	plane_root.add_child(cabin_light)

	var beacon := OmniLight3D.new()
	beacon.name = "BeaconLight"
	beacon.light_color = Color(1.0, 0.18, 0.12)
	beacon.light_energy = 2.0
	beacon.omni_range = 28.0
	beacon.position = Vector3(0, 8.0, 0.5)
	plane_root.add_child(beacon)

	var plane_label := Label3D.new()
	plane_label.name = "PlaneLabel"
	plane_label.text = "LAST RESCUE PLANE"
	plane_label.font_size = 38
	plane_label.modulate = Color(0.95, 0.88, 0.45)
	plane_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	plane_label.outline_size = 10
	plane_label.outline_modulate = Color(0, 0, 0)
	plane_label.position = Vector3(0, 9.5, 0)
	plane_root.add_child(plane_label)

	var boarding := Area3D.new()
	boarding.name = "BoardingTrigger"
	boarding.collision_layer = 0
	boarding.collision_mask = StreetConstants.PLAYER_COLLISION_LAYER | 1
	boarding.position = Vector3(0, 2.5, -3.0)
	boarding.body_entered.connect(on_boarding_reached)
	var boarding_col := CollisionShape3D.new()
	var boarding_box := BoxShape3D.new()
	boarding_box.size = Vector3(14, 6, 16)
	boarding_col.shape = boarding_box
	boarding.add_child(boarding_col)
	plane_root.add_child(boarding)


static func _make_olive_mat(color: Color, roughness: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.15
	mat.roughness = roughness
	return mat


static func _make_glass_mat() -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = GLASS
	mat.metallic = 0.05
	mat.roughness = 0.12
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat


static func _add_box(
	parent: Node3D,
	size: Vector3,
	pos: Vector3,
	mat: StandardMaterial3D
) -> void:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = mat
	mesh_instance.position = pos
	parent.add_child(mesh_instance)


static func _add_engine_pod(
	parent: Node3D,
	pos: Vector3,
	dark_mat: StandardMaterial3D,
	body_mat: StandardMaterial3D
) -> void:
	var strut := MeshInstance3D.new()
	var strut_mesh := BoxMesh.new()
	strut_mesh.size = Vector3(0.22, 1.1, 0.22)
	strut.mesh = strut_mesh
	strut.material_override = dark_mat
	strut.position = pos + Vector3(0, 0.55, 0)
	parent.add_child(strut)

	var nacelle := MeshInstance3D.new()
	var nacelle_mesh := CylinderMesh.new()
	nacelle_mesh.top_radius = 0.55
	nacelle_mesh.bottom_radius = 0.62
	nacelle_mesh.height = 2.4
	nacelle.mesh = nacelle_mesh
	nacelle.material_override = body_mat
	nacelle.position = pos
	nacelle.rotation_degrees = Vector3(0, 0, 90)
	parent.add_child(nacelle)

	var intake := MeshInstance3D.new()
	var intake_mesh := CylinderMesh.new()
	intake_mesh.top_radius = 0.38
	intake_mesh.bottom_radius = 0.42
	intake_mesh.height = 0.35
	intake.mesh = intake_mesh
	var intake_mat := StandardMaterial3D.new()
	intake_mat.albedo_color = Color(0.14, 0.14, 0.16)
	intake_mat.metallic = 0.35
	intake_mat.roughness = 0.55
	intake.material_override = intake_mat
	intake.position = pos + Vector3(0, 0, -1.35)
	intake.rotation_degrees = Vector3(0, 0, 90)
	parent.add_child(intake)


static func _add_landing_gear(parent: Node3D, pos: Vector3, tire_radius: float) -> void:
	var leg_mat := StandardMaterial3D.new()
	leg_mat.albedo_color = OLIVE_DARK
	leg_mat.metallic = 0.2
	leg_mat.roughness = 0.85

	var leg := MeshInstance3D.new()
	var leg_mesh := BoxMesh.new()
	leg_mesh.size = Vector3(0.18, pos.y, 0.18)
	leg.mesh = leg_mesh
	leg.material_override = leg_mat
	leg.position = Vector3(pos.x, pos.y * 0.5, pos.z)
	parent.add_child(leg)

	var tire := MeshInstance3D.new()
	var tire_mesh := CylinderMesh.new()
	tire_mesh.top_radius = tire_radius
	tire_mesh.bottom_radius = tire_radius
	tire_mesh.height = 0.42
	tire.mesh = tire_mesh
	var tire_mat := StandardMaterial3D.new()
	tire_mat.albedo_color = RUBBER
	tire_mat.roughness = 0.95
	tire.material_override = tire_mat
	tire.position = Vector3(pos.x, tire_radius * 0.42, pos.z)
	tire.rotation_degrees = Vector3(0, 0, 90)
	parent.add_child(tire)


static func _add_roundel(parent: Node3D, pos: Vector3) -> void:
	var disc := MeshInstance3D.new()
	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = 0.55
	disc_mesh.bottom_radius = 0.55
	disc_mesh.height = 0.06
	disc.mesh = disc_mesh
	var disc_mat := StandardMaterial3D.new()
	disc_mat.albedo_color = Color(0.9, 0.9, 0.88)
	disc.material_override = disc_mat
	disc.position = pos
	disc.rotation_degrees = Vector3(0, 0, 90)
	parent.add_child(disc)

	var face_offset := 0.05 if pos.x < 0.0 else -0.05
	for stripe_idx in range(3):
		var stripe := MeshInstance3D.new()
		var stripe_mesh := BoxMesh.new()
		stripe_mesh.size = Vector3(0.08, 0.12, 0.46)
		stripe.mesh = stripe_mesh
		var stripe_mat := StandardMaterial3D.new()
		stripe_mat.albedo_color = ROUNDEL_RED if stripe_idx != 1 else Color(0.92, 0.92, 0.9)
		stripe.material_override = stripe_mat
		stripe.position = pos + Vector3(face_offset, float(stripe_idx - 1) * 0.16, 0)
		parent.add_child(stripe)


static func _add_nose_shield(parent: Node3D, pos: Vector3) -> void:
	var shield := MeshInstance3D.new()
	var shield_mesh := BoxMesh.new()
	shield_mesh.size = Vector3(0.06, 0.7, 0.55)
	shield.mesh = shield_mesh
	var shield_mat := StandardMaterial3D.new()
	shield_mat.albedo_color = NOSE_SHIELD
	shield_mat.roughness = 0.75
	shield.material_override = shield_mat
	shield.position = pos
	parent.add_child(shield)

	var cross := MeshInstance3D.new()
	var cross_mesh := BoxMesh.new()
	cross_mesh.size = Vector3(0.07, 0.42, 0.1)
	cross.mesh = cross_mesh
	var cross_mat := StandardMaterial3D.new()
	cross_mat.albedo_color = Color(0.92, 0.9, 0.82)
	cross.material_override = cross_mat
	cross.position = pos + Vector3(0, 0, 0.02)
	parent.add_child(cross)
