extends Node3D

const RECOIL_COOLDOWN := 0.32

var can_fire := true

var gun_root: Node3D = null
var muzzle: Node3D = null

func _ready() -> void:
	_build_gun_mesh()

func _build_gun_mesh() -> void:
	for child in get_children():
		child.free()

	var root := Node3D.new()
	root.name = "GunRoot"
	root.scale = Vector3.ONE
	add_child(root)

	var body_mi := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(0.1, 0.14, 0.5)
	body_mi.mesh = body_mesh
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.22, 0.22, 0.26)
	body_mat.metallic = 0.8
	body_mat.roughness = 0.3
	body_mi.material_override = body_mat
	body_mi.position = Vector3(0, 0, -0.1)
	root.add_child(body_mi)

	var barrel_mi := MeshInstance3D.new()
	var barrel_mesh := BoxMesh.new()
	barrel_mesh.size = Vector3(0.06, 0.06, 0.42)
	barrel_mi.mesh = barrel_mesh
	barrel_mi.material_override = body_mat
	barrel_mi.position = Vector3(0, 0.02, -0.52)
	root.add_child(barrel_mi)

	var scope_mi := MeshInstance3D.new()
	var scope_mesh := BoxMesh.new()
	scope_mesh.size = Vector3(0.07, 0.07, 0.14)
	scope_mi.mesh = scope_mesh
	scope_mi.material_override = body_mat
	scope_mi.position = Vector3(0, 0.1, -0.15)
	root.add_child(scope_mi)

	var grip_mi := MeshInstance3D.new()
	var grip_mesh := BoxMesh.new()
	grip_mesh.size = Vector3(0.08, 0.2, 0.12)
	grip_mi.mesh = grip_mesh
	var grip_mat := StandardMaterial3D.new()
	grip_mat.albedo_color = Color(0.32, 0.22, 0.14)
	grip_mi.material_override = grip_mat
	grip_mi.position = Vector3(0, -0.12, 0.06)
	grip_mi.rotation_degrees.x = 14.0
	root.add_child(grip_mi)

	var muzzle_node := Node3D.new()
	muzzle_node.name = "Muzzle"
	muzzle_node.position = Vector3(0, 0.02, -0.78)
	root.add_child(muzzle_node)

	gun_root = root
	muzzle = muzzle_node

func fire() -> void:
	if not can_fire:
		return
	can_fire = false
	AudioManager.play_sfx("gunshot", randf_range(0.92, 1.08), -6.0)

	if gun_root:
		var tween := create_tween()
		tween.tween_property(gun_root, "position:z", 0.06, 0.04)
		tween.tween_property(gun_root, "position:z", 0.0, 0.1)
		_flash_muzzle()

	await get_tree().create_timer(RECOIL_COOLDOWN).timeout
	can_fire = true

func _flash_muzzle() -> void:
	if muzzle == null:
		return
	var flash := OmniLight3D.new()
	flash.light_color = Color(1.0, 0.75, 0.35)
	flash.light_energy = 3.0
	flash.omni_range = 2.5
	muzzle.add_child(flash)
	var tween := create_tween()
	tween.tween_property(flash, "light_energy", 0.0, 0.08)
	tween.tween_callback(flash.queue_free)
