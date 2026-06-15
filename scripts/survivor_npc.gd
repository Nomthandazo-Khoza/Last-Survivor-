extends CharacterBody3D

const FOLLOW_SPEED := 3.2
const FOLLOW_DIST := 2.8
const GRAVITY := -9.8
const MAX_HEALTH := 50

var health := MAX_HEALTH
var player: Node3D = null
var game_manager = null
var is_rescued := false
var is_dead := false
var panic_timer := 0.0

func _ready() -> void:
	game_manager = get_node("/root/GameManager")
	player = get_tree().get_first_node_in_group("player")
	add_to_group("survivor")
	add_to_group("interactable")
	_build_body()
	_build_health_bar()
	_build_interact_prompt()

func _build_body() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.8
	cap.radius = 0.3
	col.shape = cap
	col.position.y = 0.9
	add_child(col)

	var body_root := Node3D.new()
	add_child(body_root)

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.76, 0.60, 0.46)

	var jacket_mat := StandardMaterial3D.new()
	jacket_mat.albedo_color = Color(0.18, 0.28, 0.45)

	var trouser_mat := StandardMaterial3D.new()
	trouser_mat.albedo_color = Color(0.25, 0.25, 0.28)

	var head := MeshInstance3D.new()
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.35, 0.38, 0.35)
	head.mesh = head_mesh
	head.set_surface_override_material(0, skin_mat)
	head.position = Vector3(0, 1.65, 0)
	body_root.add_child(head)

	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.50, 0.60, 0.28)
	torso.mesh = torso_mesh
	torso.set_surface_override_material(0, jacket_mat)
	torso.position = Vector3(0, 1.15, 0)
	body_root.add_child(torso)

	var arm_l := MeshInstance3D.new()
	var arm_l_mesh := BoxMesh.new()
	arm_l_mesh.size = Vector3(0.15, 0.55, 0.15)
	arm_l.mesh = arm_l_mesh
	arm_l.set_surface_override_material(0, jacket_mat)
	arm_l.position = Vector3(-0.38, 1.15, 0)
	body_root.add_child(arm_l)

	var arm_r := MeshInstance3D.new()
	var arm_r_mesh := BoxMesh.new()
	arm_r_mesh.size = Vector3(0.15, 0.55, 0.15)
	arm_r.mesh = arm_r_mesh
	arm_r.set_surface_override_material(0, jacket_mat)
	arm_r.position = Vector3(0.38, 1.15, 0)
	body_root.add_child(arm_r)

	var leg_l := MeshInstance3D.new()
	var leg_l_mesh := BoxMesh.new()
	leg_l_mesh.size = Vector3(0.18, 0.65, 0.18)
	leg_l.mesh = leg_l_mesh
	leg_l.set_surface_override_material(0, trouser_mat)
	leg_l.position = Vector3(-0.14, 0.38, 0)
	body_root.add_child(leg_l)

	var leg_r := MeshInstance3D.new()
	var leg_r_mesh := BoxMesh.new()
	leg_r_mesh.size = Vector3(0.18, 0.65, 0.18)
	leg_r.mesh = leg_r_mesh
	leg_r.set_surface_override_material(0, trouser_mat)
	leg_r.position = Vector3(0.14, 0.38, 0)
	body_root.add_child(leg_r)

func _build_health_bar() -> void:
	var bar := ProgressBar.new()
	bar.name = "HealthBar"
	bar.max_value = MAX_HEALTH
	bar.value = MAX_HEALTH
	bar.custom_minimum_size = Vector2(60, 8)

	var label := Label3D.new()
	label.name = "HealthLabel"
	label.text = "SURVIVOR"
	label.font_size = 28
	label.modulate = Color(0.2, 1.0, 0.4)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0, 2.2, 0)
	add_child(label)

func _build_interact_prompt() -> void:
	var prompt := Label3D.new()
	prompt.name = "InteractPrompt"
	prompt.text = "[E] Rescue"
	prompt.font_size = 24
	prompt.modulate = Color(1.0, 1.0, 0.2)
	prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	prompt.position = Vector3(0, 2.6, 0)
	add_child(prompt)

func _physics_process(delta: float) -> void:
	if is_dead or game_manager == null or not game_manager.is_playing():
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	if is_rescued:
		_follow_player(delta)
		_check_nearby_zombies(delta)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	move_and_slide()

func _follow_player(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
		if player == null:
			return

	var dist := global_position.distance_to(player.global_position)
	if dist > FOLLOW_DIST:
		var dir := player.global_position - global_position
		dir.y = 0.0
		dir = dir.normalized()
		var spd := FOLLOW_SPEED
		if panic_timer > 0.0:
			spd = FOLLOW_SPEED * 1.6
		velocity.x = dir.x * spd
		velocity.z = dir.z * spd
		var angle := atan2(dir.x, dir.z)
		rotation.y = lerp_angle(rotation.y, angle, delta * 8.0)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

func _check_nearby_zombies(delta: float) -> void:
	panic_timer -= delta
	var zombies := get_tree().get_nodes_in_group("zombie")
	for z in zombies:
		if global_position.distance_to(z.global_position) < 6.0:
			panic_timer = 2.0
			var lbl := get_node_or_null("HealthLabel") as Label3D
			if lbl:
				lbl.modulate = Color(1.0, 0.5, 0.1)
			return

	var lbl := get_node_or_null("HealthLabel") as Label3D
	if lbl and is_rescued:
		lbl.modulate = Color(0.2, 1.0, 0.4)

func rescue() -> void:
	if is_rescued or is_dead:
		return
	is_rescued = true

	var prompt := get_node_or_null("InteractPrompt")
	if prompt:
		prompt.visible = false

	if game_manager and game_manager.has_method("rescue_survivor"):
		game_manager.rescue_survivor()
	AudioManager.play_sfx("rescue", 1.0, -2.0)

	var lbl := get_node_or_null("HealthLabel") as Label3D
	if lbl:
		lbl.text = "FOLLOWING"

func take_damage(amount: int) -> void:
	if is_dead:
		return
	health -= amount
	var lbl := get_node_or_null("HealthLabel") as Label3D
	if lbl:
		lbl.text = "HP: " + str(health)
	if health <= 0:
		_die()

func _die() -> void:
	is_dead = true
	if game_manager and game_manager.has_method("lose_survivor"):
		game_manager.lose_survivor()

	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees:z", 90.0, 0.4)
	await tween.finished
	await get_tree().create_timer(1.5).timeout
	queue_free()

func interact() -> void:
	rescue()

func get_interact_prompt() -> String:
	if is_rescued:
		return ""
	return "Press E to rescue survivor"
