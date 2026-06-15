class_name KitSpawner
extends Object

static func _merge_geometry_aabb(
	node: Node,
	parent_xform: Transform3D,
	merged: AABB,
	has_bounds: bool
) -> Dictionary:
	var local_xform: Transform3D = parent_xform * node.transform
	if node is GeometryInstance3D:
		var gi := node as GeometryInstance3D
		var local_aabb := gi.get_aabb()
		var world_aabb: AABB = local_xform * local_aabb
		if not has_bounds:
			merged = world_aabb
			has_bounds = true
		else:
			merged = merged.merge(world_aabb)
	for child in node.get_children():
		var result := _merge_geometry_aabb(child, local_xform, merged, has_bounds)
		merged = result["aabb"]
		has_bounds = result["has_bounds"]
	return {"aabb": merged, "has_bounds": has_bounds}


static func get_node_visual_aabb(root: Node3D) -> AABB:
	var result := _merge_geometry_aabb(root, Transform3D.IDENTITY, AABB(), false)
	if not result["has_bounds"]:
		return AABB()
	return result["aabb"]


static func spawn_building(
	parent: Node3D,
	model_path: String,
	row_x: float,
	z_pos: float,
	rot_y: float,
	scale: Vector3
) -> bool:
	var scene: PackedScene = load(model_path) as PackedScene
	if scene == null:
		push_warning("KitSpawner: Could not load " + model_path)
		return false
	var inst: Node3D = scene.instantiate() as Node3D
	if inst == null:
		push_warning("KitSpawner: Could not instantiate " + model_path)
		return false
	inst.scale = scale
	inst.rotation_degrees.y = rot_y
	inst.position = Vector3(row_x, 0.0, z_pos)
	parent.add_child(inst)

	var aabb := get_node_visual_aabb(inst)
	if aabb.size.length_squared() < 0.0001:
		inst.queue_free()
		return false

	inst.position = Vector3(row_x, -aabb.position.y, z_pos)
	_attach_collision_from_aabb(inst, aabb, row_x)
	return true


static func spawn_prop(
	parent: Node3D,
	model_path: String,
	pos: Vector3,
	rot_y: float,
	scale: Vector3
) -> bool:
	var scene: PackedScene = load(model_path) as PackedScene
	if scene == null:
		push_warning("KitSpawner: Could not load " + model_path)
		return false
	var inst: Node3D = scene.instantiate() as Node3D
	if inst == null:
		return false
	inst.scale = scale
	inst.rotation_degrees.y = rot_y
	parent.add_child(inst)
	var aabb := get_node_visual_aabb(inst)
	if aabb.size.length_squared() > 0.0001:
		inst.position = Vector3(pos.x, -aabb.position.y + pos.y, pos.z)
	else:
		inst.position = pos
	if aabb.size.length_squared() > 0.0001:
		_attach_collision_from_aabb(inst, aabb)
	return true


static func spawn_fallback_building(parent: Node3D, row_x: float, z_pos: float, size: Vector3) -> void:
	var clamped_size := Vector3(
		maxf(size.x, StreetConstants.BUILDING_WIDTH_MIN),
		maxf(size.y, StreetConstants.BUILDING_HEIGHT_MIN),
		maxf(size.z, StreetConstants.BUILDING_DEPTH_MIN)
	)
	var sb := StaticBody3D.new()
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = clamped_size
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.25, 0.23, 0.20)
	mi.set_surface_override_material(0, mat)
	sb.add_child(mi)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = clamped_size
	col.shape = box
	sb.add_child(col)
	var place_x := row_x
	if row_x < 0.0:
		place_x -= clamped_size.x * 0.3
	else:
		place_x += clamped_size.x * 0.3
	sb.position = Vector3(place_x, clamped_size.y * 0.5, z_pos)
	sb.collision_layer = StreetConstants.WORLD_COLLISION_LAYER
	parent.add_child(sb)


static func _has_physics_body(node: Node) -> bool:
	if node is StaticBody3D or node is AnimatableBody3D or node is RigidBody3D:
		return true
	for child in node.get_children():
		if _has_physics_body(child):
			return true
	return false


static func _attach_collision_from_aabb(
	root: Node3D,
	aabb: AABB,
	row_x: float = 0.0,
	inflate: float = 1.04
) -> void:
	if aabb.size.length_squared() < 0.0001:
		return
	# Skip flat ground decals / lane paint — not walls.
	if aabb.size.y < 0.2 and aabb.size.x > 1.5 and aabb.size.z > 1.5:
		return

	var existing := root.get_node_or_null("AutoCollision")
	if existing:
		existing.queue_free()

	var size := aabb.size * inflate
	var center := aabb.get_center()
	var road_edge := StreetConstants.ROAD_STRIP_WIDTH * 0.5 + 0.75
	if row_x < -1.0:
		var max_local_x := -road_edge - row_x
		var half_x := size.x * 0.5
		if center.x + half_x > max_local_x:
			var new_half_x := maxf(max_local_x - center.x, 0.6)
			size.x = new_half_x * 2.0
	elif row_x > 1.0:
		var min_local_x := road_edge - row_x
		var half_x := size.x * 0.5
		if center.x - half_x < min_local_x:
			var new_half_x := maxf(center.x - min_local_x, 0.6)
			size.x = new_half_x * 2.0

	var body := StaticBody3D.new()
	body.name = "AutoCollision"
	body.collision_layer = StreetConstants.WORLD_COLLISION_LAYER
	body.collision_mask = 0

	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = center
	body.add_child(col)
	root.add_child(body)
