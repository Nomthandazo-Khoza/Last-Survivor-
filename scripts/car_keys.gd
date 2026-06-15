extends Node3D

# Glowing car keys pickup on the ground
var collected = false

func _ready():
	add_to_group("interactable")
	_build_mesh()
	# Pulse glow animation
	var tween = create_tween().set_loops()
	tween.tween_property(self, "position:y", position.y + 0.3, 0.8).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", position.y, 0.8).set_ease(Tween.EASE_IN_OUT)

func _build_mesh():
	# Key fob — small yellow box
	var mi = MeshInstance3D.new()
	var bm = BoxMesh.new()
	bm.size = Vector3(0.25, 0.1, 0.35)
	mi.mesh = bm
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 0.85, 0.1)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.85, 0.1)
	mat.emission_energy_multiplier = 4.0
	mi.set_surface_override_material(0, mat)
	add_child(mi)

	# OmniLight for glow
	var light = OmniLight3D.new()
	light.light_color = Color(1.0, 0.9, 0.3)
	light.light_energy = 3.0
	light.omni_range = 5.0
	add_child(light)

	var lbl = Label3D.new()
	lbl.text = "CAR KEYS"
	lbl.font_size = 22
	lbl.modulate = Color(1.0, 0.9, 0.1)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0, 0.8, 0)
	add_child(lbl)

	var sb := StaticBody3D.new()
	sb.name = "PickupCollider"
	sb.collision_layer = StreetConstants.WORLD_COLLISION_LAYER
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.9, 0.7, 0.9)
	col.shape = box
	col.position = Vector3(0, 0.35, 0)
	sb.add_child(col)
	add_child(sb)

func interact():
	if collected:
		return
	collected = true
	var gm = get_node_or_null("/root/GameManager")
	if gm and gm.has_method("collect_car_keys"):
		gm.collect_car_keys()
	AudioManager.play_sfx("pickup_keys", 1.0, -2.0)
	queue_free()

func get_interact_prompt() -> String:
	return "Press E — Car Keys"
