extends VehicleBody3D

const DRIVE_FORCE := 340.0
const BRAKE_FORCE := 58.0
const STEER_MAX := 0.48
const STEER_SPEED := 3.8
const MAX_HEALTH := 100
var car_health = MAX_HEALTH
var player_inside = false
var player_node: Node3D = null
var game_manager = null
var current_steer = 0.0
var can_enter = false   # only true after keys collected
var _driver_visual: Node3D = null

func _ready():
	add_to_group("interactable")
	collision_mask = StreetConstants.WORLD_COLLISION_LAYER
	continuous_cd = true
	game_manager = get_node_or_null("/root/GameManager")
	player_node = get_tree().get_first_node_in_group("player")
	mass = 1400.0
	center_of_mass = Vector3(0.0, -0.4, 0.1)
	angular_damp = 3.5
	_build_car()
	_build_driver_visual()
	_build_enter_prompt()

func _build_car():
	# Car body — dark grey box
	var body_mi = MeshInstance3D.new()
	var body_mesh = BoxMesh.new()
	body_mesh.size = Vector3(2.2, 0.8, 4.5)
	body_mi.mesh = body_mesh
	var body_mat = StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.18, 0.18, 0.20)
	body_mat.metallic = 0.6
	body_mat.roughness = 0.5
	body_mi.set_surface_override_material(0, body_mat)
	body_mi.position = Vector3(0, 0.5, 0)
	add_child(body_mi)

	# Windscreen — dark tinted box
	var wind_mi = MeshInstance3D.new()
	var wind_mesh = BoxMesh.new()
	wind_mesh.size = Vector3(1.9, 0.55, 0.08)
	wind_mi.mesh = wind_mesh
	var wind_mat = StandardMaterial3D.new()
	wind_mat.albedo_color = Color(0.1, 0.15, 0.25, 0.6)
	wind_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wind_mi.set_surface_override_material(0, wind_mat)
	wind_mi.position = Vector3(0, 0.85, -1.6)
	wind_mi.rotation_degrees.x = -20
	add_child(wind_mi)

	# Roof
	var roof_mi = MeshInstance3D.new()
	var roof_mesh = BoxMesh.new()
	roof_mesh.size = Vector3(2.0, 0.12, 2.4)
	roof_mi.mesh = roof_mesh
	roof_mi.set_surface_override_material(0, body_mat)
	roof_mi.position = Vector3(0, 1.0, 0)
	add_child(roof_mi)

	# Collision body
	var col = CollisionShape3D.new()
	var box = BoxShape3D.new()
	box.size = Vector3(2.2, 1.1, 4.5)
	col.shape = box
	col.position.y = 0.5
	add_child(col)

	# Headlights
	var light_l = OmniLight3D.new()
	light_l.light_color = Color(1.0, 0.95, 0.8)
	light_l.light_energy = 7.0
	light_l.omni_range = 30.0
	light_l.position = Vector3(-0.7, 0.5, -2.3)
	add_child(light_l)
	var light_r = OmniLight3D.new()
	light_r.light_color = Color(1.0, 0.95, 0.8)
	light_r.light_energy = 7.0
	light_r.omni_range = 30.0
	light_r.position = Vector3(0.7, 0.5, -2.3)
	add_child(light_r)

	# 4 VehicleWheel3D nodes
	var wheel_positions = [
		Vector3(-1.0, 0.0, 1.6),  # front left
		Vector3(1.0, 0.0, 1.6),   # front right
		Vector3(-1.0, 0.0, -1.6), # rear left
		Vector3(1.0, 0.0, -1.6),  # rear right
	]
	for i in range(4):
		var wheel = VehicleWheel3D.new()
		wheel.position = wheel_positions[i]
		wheel.wheel_radius = 0.38
		wheel.suspension_travel = 0.2
		wheel.suspension_stiffness = 18.0
		if i < 2:
			wheel.use_as_steering = true
		else:
			wheel.use_as_traction = true
		# Wheel mesh
		var wmi = MeshInstance3D.new()
		var cyl = CylinderMesh.new()
		cyl.height = 0.28
		cyl.top_radius = 0.38
		cyl.bottom_radius = 0.38
		wmi.mesh = cyl
		wmi.rotation_degrees.z = 90
		var wmat = StandardMaterial3D.new()
		wmat.albedo_color = Color(0.08, 0.08, 0.08)
		wmi.set_surface_override_material(0, wmat)
		wheel.add_child(wmi)
		add_child(wheel)

func _build_driver_visual() -> void:
	_driver_visual = Node3D.new()
	_driver_visual.name = "DriverVisual"

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.78, 0.62, 0.48)
	skin_mat.roughness = 0.85

	var jacket_mat := StandardMaterial3D.new()
	jacket_mat.albedo_color = Color(0.15, 0.18, 0.28)
	jacket_mat.roughness = 0.7

	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.58, 0.38, 0.42)
	torso.mesh = torso_mesh
	torso.set_surface_override_material(0, jacket_mat)
	torso.position = Vector3(0, 1.1, 0.1)
	_driver_visual.add_child(torso)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head.mesh = head_mesh
	head.set_surface_override_material(0, skin_mat)
	head.position = Vector3(0, 1.42, 0.05)
	_driver_visual.add_child(head)

	_driver_visual.visible = false
	add_child(_driver_visual)


func _build_enter_prompt():
	var prompt = Label3D.new()
	prompt.name = "EnterPrompt"
	prompt.text = "[E] Enter Car"
	prompt.font_size = 26
	prompt.modulate = Color(1.0, 1.0, 0.2)
	prompt.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	prompt.position = Vector3(0, 2.2, 0)
	prompt.visible = false
	add_child(prompt)

func _physics_process(delta):
	if not game_manager or not game_manager.is_playing():
		return

	_stabilize_upright(delta)

	# Update enter prompt visibility
	var prompt = get_node_or_null("EnterPrompt") as Label3D
	if prompt and player_node:
		var dist = global_position.distance_to(player_node.global_position)
		prompt.visible = can_enter and not player_inside and dist < 4.0

	if not player_inside:
		engine_force = 0
		brake = BRAKE_FORCE
		return

	var throttle := 0.0
	var steer_input := 0.0
	if Input.is_action_pressed("move_forward") or Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		throttle = DRIVE_FORCE
	if Input.is_action_pressed("move_back") or Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		throttle = -DRIVE_FORCE * 0.6
	if Input.is_action_pressed("move_left") or Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		steer_input = 1.0
	if Input.is_action_pressed("move_right") or Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		steer_input = -1.0

	if player_node and player_node.has_method("get_touch_move"):
		var touch_move: Vector2 = player_node.get_touch_move()
		if touch_move.length() > 0.05:
			throttle = -touch_move.y * DRIVE_FORCE
			steer_input = touch_move.x

	engine_force = throttle
	brake = BRAKE_FORCE * 0.3 if throttle == 0.0 else 0.0
	current_steer = lerpf(current_steer, steer_input * STEER_MAX, delta * STEER_SPEED)
	steering = current_steer

	if player_inside:
		AudioManager.update_airport_drone(global_position.z)

func interact():
	if not can_enter:
		return
	if player_inside:
		_exit_car()
	else:
		_enter_car()

func get_interact_prompt() -> String:
	if not can_enter:
		return "Need car keys first"
	if player_inside:
		return "Press E — Exit Car"
	if player_node:
		var dist = global_position.distance_to(player_node.global_position)
		if dist < 4.0:
			return "Press E — Enter Car"
	return ""

func _enter_car():
	player_inside = true
	if player_node and player_node.has_method("enter_vehicle"):
		player_node.enter_vehicle(self)
	if _driver_visual:
		_driver_visual.visible = true
	if game_manager and game_manager.has_method("on_player_entered_car"):
		game_manager.on_player_entered_car()
	var prompt = get_node_or_null("EnterPrompt") as Label3D
	if prompt:
		prompt.visible = false

func _exit_car():
	player_inside = false
	engine_force = 0.0
	steering = 0.0
	current_steer = 0.0
	brake = BRAKE_FORCE
	_stabilize_upright(1.0, true)
	if _driver_visual:
		_driver_visual.visible = false
	if player_node and player_node.has_method("exit_vehicle"):
		var side := global_transform.basis.x.normalized()
		var eject_pos := global_position + side * 3.2 + Vector3(0, 0.8, 0)
		player_node.exit_vehicle(eject_pos, _get_travel_forward())


func _get_travel_forward() -> Vector3:
	var airport_dir := Vector3(0.0, 0.0, 1.0)
	var flat := -global_transform.basis.z
	flat.y = 0.0
	if flat.length() > 0.15 and global_transform.basis.y.dot(Vector3.UP) > 0.55:
		flat = flat.normalized()
		if flat.dot(airport_dir) >= 0.0:
			return flat
		return -flat
	return airport_dir


func _stabilize_upright(delta: float, force_snap: bool = false) -> void:
	var up := global_transform.basis.y
	var upright := up.dot(Vector3.UP)
	if upright > 0.98 and not force_snap:
		return

	var flat_fwd := -global_transform.basis.z
	flat_fwd.y = 0.0
	if flat_fwd.length() < 0.15 or upright < 0.45:
		flat_fwd = Vector3(0.0, 0.0, 1.0)
	else:
		flat_fwd = flat_fwd.normalized()
		if flat_fwd.dot(Vector3(0.0, 0.0, 1.0)) < 0.0:
			flat_fwd = -flat_fwd

	var target_basis := Basis.looking_at(flat_fwd, Vector3.UP)
	var blend := 0.18 if force_snap else clampf(delta * 5.0, 0.04, 0.14)
	if upright < 0.45:
		blend = maxf(blend, 0.35 if force_snap else 0.2)
	global_transform.basis = global_transform.basis.slerp(target_basis, blend)
	angular_velocity *= 0.7 if force_snap else 0.92
	if upright < 0.25:
		linear_velocity *= 0.85

func enable_keys():
	can_enter = true

# Zombies hitting the car deal damage
func take_damage(amount: int):
	car_health -= amount
	if car_health <= 0:
		_car_destroyed()

func _car_destroyed():
	# Force player out before destroying
	if player_inside:
		_exit_car()
	if game_manager and game_manager.has_method("die_from_car"):
		game_manager.die_from_car()
