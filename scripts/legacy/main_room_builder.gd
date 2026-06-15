extends Node3D

func _ready():
	GameManager.reset_game_state()
	setup_environment()
	build_room()
	setup_lighting()
	spawn_objects()
	spawn_enemies()
	var hud = get_node_or_null("HUD")
	if hud:
		hud.set_objective("OBJECTIVE: Collect both batteries (0/2)")

func setup_environment():
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.01, 0.01, 0.02)
	env.ambient_light_color = Color(0.08, 0.05, 0.02)
	env.ambient_light_energy = 0.3
	env.fog_enabled = true
	env.fog_density = 0.02
	env.fog_light_color = Color(0.1, 0.05, 0.0)
	env.glow_enabled = true
	env.glow_intensity = 1.0
	env.glow_bloom = 0.4
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.2
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.15
	env.adjustment_saturation = 1.1
	var world_env = WorldEnvironment.new()
	world_env.environment = env
	add_child(world_env)

func make_material(color: Color, emission: Color = Color.BLACK, emission_energy: float = 0.0) -> StandardMaterial3D:
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	if emission != Color.BLACK:
		mat.emission_enabled = true
		mat.emission = emission
		mat.emission_energy_multiplier = emission_energy
	return mat

func make_box(pos: Vector3, size: Vector3, mat: StandardMaterial3D) -> CSGBox3D:
	var box = CSGBox3D.new()
	box.size = size
	box.position = pos
	box.material = mat
	box.use_collision = true
	return box

func make_interactable(name: String, pos: Vector3, size: Vector3, mat: StandardMaterial3D, script_path: String) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = name
	body.position = pos
	body.set_script(load(script_path))

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)

	return body

func build_room():
	var room = Node3D.new()
	room.name = "Room"
	add_child(room)

	var floor_mat = make_material(Color(0.1, 0.08, 0.06))
	var wall_mat = make_material(Color(0.14, 0.11, 0.08))
	var ceil_mat = make_material(Color(0.07, 0.06, 0.05))
	var metal_mat = make_material(Color(0.25, 0.22, 0.18))
	var pipe_mat = make_material(Color(0.3, 0.25, 0.2))
	var glow_orange = make_material(Color(0.2, 0.1, 0.0), Color(1.0, 0.4, 0.0), 2.0)
	var glow_red = make_material(Color(0.2, 0.0, 0.0), Color(1.0, 0.0, 0.0), 1.5)
	var warn_mat = make_material(Color(0.6, 0.5, 0.0), Color(1.0, 0.8, 0.0), 1.0)

	room.add_child(make_box(Vector3(0, -0.1, 0), Vector3(20, 0.2, 14), floor_mat))
	room.add_child(make_box(Vector3(0, 5.1, 0), Vector3(20, 0.2, 14), ceil_mat))

	room.add_child(make_box(Vector3(0, 2.5, -7), Vector3(20, 5, 0.3), wall_mat))
	room.add_child(make_box(Vector3(-10, 2.5, 0), Vector3(0.3, 5, 14), wall_mat))
	room.add_child(make_box(Vector3(10, 2.5, 0), Vector3(0.3, 5, 14), wall_mat))
	room.add_child(make_box(Vector3(-3, 2.5, 7), Vector3(14, 5, 0.3), wall_mat))
	room.add_child(make_box(Vector3(6, 2.5, 7), Vector3(8, 5, 0.3), wall_mat))

	room.add_child(make_box(Vector3(1.8, 2.5, 7), Vector3(0.25, 5, 0.4), metal_mat))
	room.add_child(make_box(Vector3(-1.8, 2.5, 7), Vector3(0.25, 5, 0.4), metal_mat))
	room.add_child(make_box(Vector3(0, 4.8, 7), Vector3(3.8, 0.25, 0.4), metal_mat))

	room.add_child(make_box(Vector3(-4, 0.02, 0), Vector3(0.15, 0.05, 12), glow_orange))
	room.add_child(make_box(Vector3(4, 0.02, 0), Vector3(0.15, 0.05, 12), glow_orange))

	room.add_child(make_box(Vector3(2.0, 2.5, 6.9), Vector3(0.2, 5, 0.15), warn_mat))
	room.add_child(make_box(Vector3(-2.0, 2.5, 6.9), Vector3(0.2, 5, 0.15), warn_mat))

	var engine_mat = make_material(Color(0.18, 0.15, 0.12))
	room.add_child(make_box(Vector3(-7, 1.5, -3), Vector3(4, 3, 5), engine_mat))
	room.add_child(make_box(Vector3(7, 1.5, -3), Vector3(4, 3, 5), engine_mat))

	var detail_mat = make_material(Color(0.08, 0.07, 0.06))
	for i in range(3):
		room.add_child(make_box(Vector3(-7, 2.0, -5 + i * 2.0), Vector3(3.5, 1.5, 0.1), detail_mat))
		room.add_child(make_box(Vector3(7, 2.0, -5 + i * 2.0), Vector3(3.5, 1.5, 0.1), detail_mat))

	for z in [-4.0, 0.0, 4.0]:
		room.add_child(make_box(Vector3(0, 4.6, z), Vector3(18, 0.2, 0.2), pipe_mat))

	for x in [-5.0, 5.0]:
		room.add_child(make_box(Vector3(x, 2.5, -2), Vector3(0.4, 5, 0.4), metal_mat))

	room.add_child(make_box(Vector3(-7, 3.2, -1.0), Vector3(0.3, 0.3, 0.3), glow_red))
	room.add_child(make_box(Vector3(7, 3.2, -1.0), Vector3(0.3, 0.3, 0.3), glow_red))

	var light_bar = make_material(Color(1.0, 0.7, 0.3), Color(1.0, 0.5, 0.1), 2.0)
	room.add_child(make_box(Vector3(-4, 4.95, 0), Vector3(0.3, 0.08, 10), light_bar))
	room.add_child(make_box(Vector3(4, 4.95, 0), Vector3(0.3, 0.08, 10), light_bar))

	var grate_mat = make_material(Color(0.12, 0.1, 0.08))
	room.add_child(make_box(Vector3(0, -0.05, 0), Vector3(6, 0.12, 4), grate_mat))

	for z in [-6.8, 6.8]:
		room.add_child(make_box(Vector3(0, 0.2, z), Vector3(19, 0.1, 0.2), metal_mat))
		room.add_child(make_box(Vector3(0, 4.8, z), Vector3(19, 0.1, 0.2), metal_mat))

func setup_lighting():
	var main_light = OmniLight3D.new()
	main_light.position = Vector3(0, 4.5, 0)
	main_light.light_color = Color(1.0, 0.6, 0.2)
	main_light.light_energy = 2.0
	main_light.omni_range = 16.0
	add_child(main_light)

	var red_light = OmniLight3D.new()
	red_light.position = Vector3(0, 4.0, 5.0)
	red_light.light_color = Color(1.0, 0.1, 0.0)
	red_light.light_energy = 2.0
	red_light.omni_range = 8.0
	add_child(red_light)

	var engine_left = OmniLight3D.new()
	engine_left.position = Vector3(-7, 2.0, -2)
	engine_left.light_color = Color(1.0, 0.4, 0.0)
	engine_left.light_energy = 1.5
	engine_left.omni_range = 6.0
	add_child(engine_left)

	var engine_right = OmniLight3D.new()
	engine_right.position = Vector3(7, 2.0, -2)
	engine_right.light_color = Color(1.0, 0.4, 0.0)
	engine_right.light_energy = 1.5
	engine_right.omni_range = 6.0
	add_child(engine_right)

	var fuse_light = OmniLight3D.new()
	fuse_light.position = Vector3(0, 2.0, -5)
	fuse_light.light_color = Color(0.2, 0.5, 1.0)
	fuse_light.light_energy = 1.0
	fuse_light.omni_range = 4.0
	add_child(fuse_light)

func spawn_objects():
	var battery_mat = make_material(Color(0.9, 0.75, 0.0), Color(1.0, 0.85, 0.0), 3.0)
	var stand_mat = make_material(Color(0.2, 0.18, 0.15))

	add_child(make_box(Vector3(-5, 0.2, 2), Vector3(0.8, 0.4, 0.8), stand_mat))
	var battery1 = make_interactable("Battery1", Vector3(-5, 0.65, 2), Vector3(0.5, 0.5, 0.5), battery_mat, "res://scripts/battery_interactable.gd")
	battery1.main = self
	add_child(battery1)

	add_child(make_box(Vector3(5, 0.2, 2), Vector3(0.8, 0.4, 0.8), stand_mat))
	var battery2 = make_interactable("Battery2", Vector3(5, 0.65, 2), Vector3(0.5, 0.5, 0.5), battery_mat, "res://scripts/battery_interactable.gd")
	battery2.main = self
	add_child(battery2)

	var fuse_base = make_material(Color(0.1, 0.12, 0.15))
	var fuse_mat = make_material(Color(0.0, 0.3, 0.9), Color(0.0, 0.5, 1.0), 4.0)
	add_child(make_box(Vector3(0, 1.5, -6.6), Vector3(2.0, 2.5, 0.4), fuse_base))
	var fuse_box = make_interactable("FuseBox", Vector3(0, 1.6, -6.4), Vector3(1.2, 0.8, 0.15), fuse_mat, "res://scripts/fuse_box_interactable.gd")
	fuse_box.main = self
	add_child(fuse_box)

	var switch_mat = make_material(Color(1.0, 0.3, 0.0), Color(1.0, 0.5, 0.0), 3.0)
	var switch1 = make_interactable("Switch1", Vector3(-6.8, 2.2, -1.0), Vector3(0.25, 0.5, 0.5), switch_mat, "res://scripts/switch_interactable.gd")
	switch1.switch_id = "switch_01"
	switch1.main = self
	add_child(switch1)

	var switch2 = make_interactable("Switch2", Vector3(6.8, 2.2, -1.0), Vector3(0.25, 0.5, 0.5), switch_mat, "res://scripts/switch_interactable.gd")
	switch2.switch_id = "switch_02"
	switch2.main = self
	add_child(switch2)

	var door_mat = make_material(Color(0.5, 0.1, 0.0), Color(1.0, 0.2, 0.0), 1.5)
	var door = make_interactable("LockedDoor", Vector3(0, 2.5, 6.85), Vector3(3.5, 5, 0.25), door_mat, "res://scripts/engine_door.gd")
	door.main = self
	add_child(door)

func spawn_enemies() -> void:
	var zombie_scene := load("res://scenes/zombie.tscn") as PackedScene
	if zombie_scene == null:
		push_error("main_room_builder: zombie.tscn not found")
		return
	var zombie := zombie_scene.instantiate()
	zombie.position = Vector3(0, 1, -4)
	add_child(zombie)
	print("Spawned zombie at ", zombie.global_position)

func collect_battery() -> void:
	GameManager.collect_battery()
	var hud = get_node_or_null("HUD")
	if hud:
		var count := GameManager.batteries_collected
		if count >= GameManager.BATTERIES_REQUIRED:
			hud.set_objective("OBJECTIVE: Activate fuse box + both engine switches")
		else:
			hud.set_objective("OBJECTIVE: Collect both batteries (%d/2)" % count)
		hud.flash_screen(Color(1, 0.85, 0, 0.4))

func activate_switch(switch_id: String) -> void:
	GameManager.activate_switch(switch_id)
	var hud = get_node_or_null("HUD")
	if hud:
		hud.flash_screen(Color(0, 0.5, 1, 0.4))
		_update_objective(hud)
	check_door()

func _update_objective(hud) -> void:
	if GameManager.check_door_unlock():
		hud.set_objective("OBJECTIVE: Door unlocked. Escape through the exit!")
	elif GameManager.batteries_collected < GameManager.BATTERIES_REQUIRED:
		hud.set_objective("OBJECTIVE: Collect both batteries (%d/2)" % GameManager.batteries_collected)
	elif "fuse_01" not in GameManager.switches_activated:
		hud.set_objective("OBJECTIVE: Activate the fuse box (back wall, blue)")
	else:
		hud.set_objective("OBJECTIVE: Activate both engine switches (left + right)")

func check_door() -> void:
	if not GameManager.check_door_unlock():
		return
	var hud = get_node_or_null("HUD")
	if hud:
		hud.set_objective("OBJECTIVE: Door unlocked. Escape!")
