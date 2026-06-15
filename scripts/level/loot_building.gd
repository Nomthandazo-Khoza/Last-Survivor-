class_name LootBuilding
extends Object

static func build(parent: Node3D) -> void:
	var root := Node3D.new()
	root.name = "LootBuilding"
	parent.add_child(root)

	var entrance_pos := Vector3(
		StreetConstants.LOOT_BUILDING_X,
		0.0,
		StreetConstants.LOOT_BUILDING_Z
	)
	KitSpawner.spawn_prop(
		root,
		StreetConstants.KIT_ENTRANCE_2X2,
		entrance_pos,
		90.0,
		Vector3.ONE
	)

	var interior_center := entrance_pos + Vector3(-3.5, 0.0, 0.0)
	_add_interior_shell(root, interior_center)

	var dim_light := OmniLight3D.new()
	dim_light.light_color = Color(0.9, 0.55, 0.25)
	dim_light.light_energy = 1.4
	dim_light.omni_range = 8.0
	dim_light.position = interior_center + Vector3(0, 2.5, 0)
	root.add_child(dim_light)

	var crate_scene: PackedScene = load("res://scenes/supply_crate.tscn") as PackedScene
	if crate_scene:
		var crate: Node3D = crate_scene.instantiate() as Node3D
		crate.position = interior_center + Vector3(0, 0.5, 0.5)
		root.add_child(crate)

	var medkit_scene: PackedScene = load("res://scenes/medkit.tscn") as PackedScene
	if medkit_scene:
		var medkit: Node3D = medkit_scene.instantiate() as Node3D
		medkit.position = interior_center + Vector3(-1.2, 0.8, -1.0)
		root.add_child(medkit)

	var hint := Label3D.new()
	hint.text = "SHELTER — SUPPLIES INSIDE"
	hint.font_size = 22
	hint.modulate = Color(1.0, 0.8, 0.35)
	hint.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	hint.position = entrance_pos + Vector3(0, 2.8, 0)
	root.add_child(hint)

	_add_interior_trigger(root, interior_center)


static func _add_interior_shell(root: Node3D, center: Vector3) -> void:
	var wall_color := Color(0.14, 0.13, 0.12)
	var floor_color := Color(0.18, 0.17, 0.16)

	_add_solid_box(root, Vector3(5.0, 0.12, 5.0), center + Vector3(0, 0.06, 0), floor_color)
	_add_solid_box(root, Vector3(5.0, 4.0, 0.2), center + Vector3(0, 2.0, -2.4), wall_color)
	_add_solid_box(root, Vector3(0.2, 4.0, 5.0), center + Vector3(-2.4, 2.0, 0), wall_color)
	_add_solid_box(root, Vector3(0.2, 4.0, 5.0), center + Vector3(2.4, 2.0, 0), wall_color)
	# Low front lip — jumpable (~0.55m) but blocks walking through the facade.
	_add_solid_box(root, Vector3(3.2, 0.55, 0.2), center + Vector3(0.8, 0.28, 2.35), wall_color)


static func _add_solid_box(
	root: Node3D,
	size: Vector3,
	pos: Vector3,
	color: Color
) -> void:
	root.add_child(StreetMeshHelpers.make_box(size, pos, color))


static func _add_interior_trigger(root: Node3D, center: Vector3) -> void:
	var area := Area3D.new()
	area.name = "LootInteriorTrigger"
	area.position = center + Vector3(0, 1.5, 0)
	var script: GDScript = load("res://scripts/story_trigger.gd") as GDScript
	area.set_script(script)
	area.set("speaker", "MARCUS")
	area.set(
		"story_line",
		"Solid walls, dim light, and supplies. Good place to regroup before pushing north."
	)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.5, 3.0, 4.5)
	col.shape = box
	area.add_child(col)
	root.add_child(area)
