extends Node3D

var is_swinging = false
var hit_bodies = []   # track what we already hit this swing

func _ready():
	# Build pipe mesh in code — no external asset needed
	_build_pipe()
	# Hitbox starts disabled
	$HitArea/CollisionShape3D.disabled = true
	$HitArea.body_entered.connect(_on_hit)

func _build_pipe():
	# Main pipe — dark metal cylinder
	var pipe_mesh = MeshInstance3D.new()
	var cyl = CylinderMesh.new()
	cyl.height = 0.85
	cyl.top_radius = 0.035
	cyl.bottom_radius = 0.035
	pipe_mesh.mesh = cyl
	var metal = StandardMaterial3D.new()
	metal.albedo_color = Color(0.28, 0.28, 0.32)
	metal.metallic = 0.85
	metal.roughness = 0.3
	pipe_mesh.set_surface_override_material(0, metal)
	# Orient cylinder along Z axis (pointing forward)
	pipe_mesh.rotation_degrees = Vector3(90, 0, 0)
	add_child(pipe_mesh)

	# Grip tape wrap — brown band near bottom
	var grip_mesh = MeshInstance3D.new()
	var grip_box = BoxMesh.new()
	grip_box.size = Vector3(0.08, 0.08, 0.22)
	grip_mesh.mesh = grip_box
	var grip_mat = StandardMaterial3D.new()
	grip_mat.albedo_color = Color(0.35, 0.20, 0.10)
	grip_mesh.set_surface_override_material(0, grip_mat)
	grip_mesh.position = Vector3(0, 0, 0.28)
	add_child(grip_mesh)

func swing():
	if is_swinging:
		return
	is_swinging = true
	hit_bodies.clear()

	# Enable hitbox for the active swing window
	$HitArea/CollisionShape3D.disabled = false

	# Swing arc — forward slash downward then recover
	var tween = create_tween()
	tween.tween_property(self, "rotation_degrees:x", -95.0, 0.10).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "rotation_degrees:x", 20.0, 0.16).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "rotation_degrees:x", 0.0, 0.12)
	await tween.finished

	$HitArea/CollisionShape3D.disabled = true
	is_swinging = false

func _on_hit(body):
	if body == null:
		return
	if body in hit_bodies:
		return
	hit_bodies.append(body)
	if body.has_method("take_damage"):
		body.take_damage(25)
		var dir = (body.global_position - global_position).normalized()
		dir.y = 0
		if body.has_method("apply_knockback"):
			body.apply_knockback(dir * 6.0)
