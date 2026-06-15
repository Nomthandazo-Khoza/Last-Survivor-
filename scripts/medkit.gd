extends Node3D

var collected = false

func _ready():
	add_to_group("interactable")
	_build_mesh()
	# Bob up and down
	var tween = create_tween().set_loops()
	tween.tween_property(self, "position:y", position.y + 0.25, 0.9).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", position.y, 0.9).set_ease(Tween.EASE_IN_OUT)

func _build_mesh():
	# Red box with white cross
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.4, 0.4, 0.4)
	mi.mesh = bm
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.1, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(0.85, 0.1, 0.1)
	mat.emission_energy_multiplier = 1.5
	mi.set_surface_override_material(0, mat)
	add_child(mi)

	# White cross bar horizontal
	var cross_h = MeshInstance3D.new()
	var cross_h_m = BoxMesh.new()
	cross_h_m.size = Vector3(0.35, 0.08, 0.09)
	cross_h.mesh = cross_h_m
	var white_mat = StandardMaterial3D.new()
	white_mat.albedo_color = Color(1, 1, 1)
	cross_h.set_surface_override_material(0, white_mat)
	cross_h.position = Vector3(0, 0, -0.21)
	add_child(cross_h)

	# White cross bar vertical
	var cross_v = MeshInstance3D.new()
	var cross_v_m = BoxMesh.new()
	cross_v_m.size = Vector3(0.08, 0.35, 0.09)
	cross_v.mesh = cross_v_m
	cross_v.set_surface_override_material(0, white_mat)
	cross_v.position = Vector3(0, 0, -0.21)
	add_child(cross_v)

	# StaticBody for raycast
	var sb = StaticBody3D.new()
	var col = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(0.5, 0.5, 0.5)
	col.shape = box
	sb.add_child(col)
	add_child(sb)

	# Glow light
	var light = OmniLight3D.new()
	light.light_color = Color(1, 0.2, 0.2)
	light.light_energy = 1.2
	light.omni_range = 3.0
	add_child(light)

func interact():
	if collected:
		return
	collected = true
	var gm = get_node_or_null("/root/GameManager")
	if gm and gm.has_method("heal_player"):
		gm.heal_player(55)
		if gm.has_method("show_story_beat"):
			gm.show_story_beat("MARCUS", "Patching up. Not dying on this street tonight.", 3.5)
	AudioManager.play_sfx("medkit", 1.0, -2.0)
	queue_free()

func get_interact_prompt() -> String:
	return "Press E — Medkit (+55 HP)"
