extends Node3D

const TIME_BONUS_SECONDS := 300.0

var collected := false

func _ready() -> void:
	add_to_group("interactable")
	_build_mesh()

func _build_mesh() -> void:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.7, 0.55, 0.7)
	mi.mesh = bm
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.35, 0.28, 0.12)
	mat.emission_enabled = true
	mat.emission = Color(0.4, 0.32, 0.1)
	mat.emission_energy_multiplier = 0.35
	mi.set_surface_override_material(0, mat)
	add_child(mi)

	var lbl := Label3D.new()
	lbl.text = "SUPPLIES"
	lbl.font_size = 20
	lbl.modulate = Color(1.0, 0.85, 0.3)
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.position = Vector3(0, 0.9, 0)
	add_child(lbl)

	var sb := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 0.7, 0.8)
	col.shape = box
	sb.add_child(col)
	add_child(sb)

func interact() -> void:
	if collected:
		return
	collected = true
	GameManager.add_time_bonus(TIME_BONUS_SECONDS)
	AudioManager.play_sfx("pickup_keys", 0.9, -2.0)
	queue_free()

func get_interact_prompt() -> String:
	return "Press E — Emergency supplies (+5 min)"
