extends CharacterBody3D

const SPEED := 5.0
const GRAVITY := 9.8
const MOUSE_SENSITIVITY := 0.003
const ROTATION_SPEED := 14.0
const AIM_SNAP_TIME := 0.35
const INTERACT_RANGE := 4.5
const INTERACT_CONE_DEGREES := 50.0
const CAMERA_DISTANCE := 5.5
const DRIVE_CAMERA_DISTANCE := 8.5
const FIRE_COOLDOWN := 0.32
const SHOOT_RANGE := 55.0
const SHOOT_DAMAGE := 20.0
const AIM_ASSIST_DEGREES := 14.0
const TOUCH_LOOK_SENS := 0.002
const TOUCH_LOOK_SPEED := 0.9
const JUMP_VELOCITY := 6.2
const COYOTE_TIME := 0.12

var hud = null
var camera_y_rotation := 0.0
var cam_x_rotation := 0.0
var pipe_weapon = null
var anim_player: AnimationPlayer = null
var anim_walk := ""
var anim_idle := ""

const PLAYER_MODEL_PATH := "res://assets/characters/player/Ely By K.Atienza.fbx"
const PLAYER_ANIM_DIR := "res://assets/characters/player/"

var movement_debug := false
var can_attack := true
var _footstep_timer := 0.0
var _aim_snap_timer := 0.0
var _touch_move := Vector2.ZERO
var _touch_look := Vector2.ZERO
var _coyote_timer := 0.0
var _jump_requested := false
var driving_car: Node3D = null
var _character_model_loaded := false

@onready var spring_arm: SpringArm3D = $CameraRoot/SpringArm
@onready var camera: Camera3D = $CameraRoot/SpringArm/PlayerCamera
@onready var camera_root: Node3D = $CameraRoot
@onready var weapon_holder: Node3D = $WeaponHolder
@onready var interact_ray: RayCast3D = $InteractRay
@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var player_model: Node3D = $PlayerModel

func _ready() -> void:
	add_to_group("player")
	# Visible mouse so on-screen FIRE / aim controls receive clicks and drags.
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	interact_ray.enabled = true
	interact_ray.target_position = Vector3(0, 0, -INTERACT_RANGE)
	interact_ray.add_exception(self)
	spring_arm.add_excluded_object(self)
	spring_arm.spring_length = CAMERA_DISTANCE
	spring_arm.margin = 0.3
	spring_arm.collision_mask = 1
	collision_layer = 2
	collision_mask = 1
	await get_tree().process_frame
	hud = get_tree().get_root().get_node_or_null("Main/HUD")
	pipe_weapon = weapon_holder
	_load_model()
	_setup_anim_player()

	if mesh.visible:
		var suit_mat := StandardMaterial3D.new()
		suit_mat.albedo_color = Color(0.15, 0.15, 0.25)
		suit_mat.metallic = 0.3
		suit_mat.roughness = 0.7
		mesh.material_override = suit_mat

func _unhandled_input(event: InputEvent) -> void:
	if not GameManager.is_playing():
		if event.is_action_pressed("ui_cancel"):
			var pause := get_tree().get_root().get_node_or_null("Main/PauseMenu")
			if pause and pause.has_method("toggle"):
				pause.toggle()
		return

	if event is InputEventMouseMotion:
		if _is_pointer_over_touch_ui():
			return
		var sens := MOUSE_SENSITIVITY * GameSettings.mouse_sensitivity
		camera_y_rotation -= event.relative.x * sens
		cam_x_rotation += event.relative.y * sens
		_clamp_camera_angles()

	if event.is_action_pressed("ui_cancel"):
		var pause := get_tree().get_root().get_node_or_null("Main/PauseMenu")
		if pause and pause.has_method("toggle"):
			pause.toggle()

func _input(event: InputEvent) -> void:
	if not GameManager.is_playing():
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed and not _is_pointer_over_touch_ui():
			shoot_weapon()

	if event.is_action_pressed("jump"):
		try_jump()

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			shoot_weapon()

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		try_interact()

	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F3:
		movement_debug = not movement_debug
		if hud and hud.has_method("set_movement_debug_visible"):
			hud.set_movement_debug_visible(movement_debug)

func _physics_process(delta: float) -> void:
	if not GameManager.is_playing():
		return

	if driving_car and is_instance_valid(driving_car):
		_update_driving(delta)
		return
	elif driving_car:
		exit_vehicle(global_position + Vector3(3.2, 0.8, 0))

	if is_on_floor():
		_coyote_timer = COYOTE_TIME
		if velocity.y < 0.0:
			velocity.y = 0.0
	else:
		_coyote_timer = maxf(_coyote_timer - delta, 0.0)
		velocity.y -= GRAVITY * delta

	if _jump_requested and _coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		_coyote_timer = 0.0
		_jump_requested = false

	var input_dir := Vector3.ZERO

	var cam_axes := _get_camera_flat_axes()
	var cam_forward: Vector3 = cam_axes.forward
	var cam_right: Vector3 = cam_axes.right

	if Input.is_action_pressed("move_forward") or Input.is_key_pressed(KEY_W):
		input_dir += cam_forward
	if Input.is_action_pressed("move_back") or Input.is_key_pressed(KEY_S):
		input_dir -= cam_forward
	if Input.is_action_pressed("move_left") or Input.is_key_pressed(KEY_A):
		input_dir -= cam_right
	if Input.is_action_pressed("move_right") or Input.is_key_pressed(KEY_D):
		input_dir += cam_right

	if _touch_move.length() > 0.12:
		input_dir += cam_forward * (-_touch_move.y)
		input_dir += cam_right * _touch_move.x

	_apply_touch_look(delta)

	var input_flat := Vector2.ZERO
	if input_dir != Vector3.ZERO:
		var dir := input_dir.normalized()
		velocity.x = dir.x * SPEED
		velocity.z = dir.z * SPEED
		input_flat = Vector2(dir.x, dir.z)
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)
		velocity.z = move_toward(velocity.z, 0.0, SPEED)

	var aim_dir := _get_aim_flat_direction()
	if aim_dir.length() > 0.001:
		var turn_speed := ROTATION_SPEED
		if _aim_snap_timer > 0.0:
			turn_speed = 28.0
		_apply_model_yaw(aim_dir, delta, turn_speed)

	if _aim_snap_timer > 0.0:
		_aim_snap_timer = maxf(_aim_snap_timer - delta, 0.0)

	move_and_slide()

	var horiz_vel := Vector2(velocity.x, velocity.z)
	if input_flat.length() < 0.05:
		horiz_vel = Vector2.ZERO
	elif horiz_vel.length() > 0.05:
		var alignment := horiz_vel.normalized().dot(input_flat.normalized())
		if alignment < 0.25:
			horiz_vel = Vector2.ZERO

	var horiz_speed := horiz_vel.length()
	if is_on_floor() and horiz_speed > 0.4:
		_footstep_timer -= delta
		if _footstep_timer <= 0.0:
			AudioManager.play_sfx("footstep", randf_range(0.88, 1.12), -8.0)
			_footstep_timer = AudioManager.FOOTSTEP_INTERVAL
	else:
		_footstep_timer = 0.0

	AudioManager.update_airport_drone(global_position.z)

	_update_animation(horiz_vel)
	_update_movement_debug()

	_update_interact_ray()
	_update_interact_prompt()

func _get_camera_flat_axes() -> Dictionary:
	# PlayerCamera global basis — matches crosshair, interact ray, and SpringArm flip.
	var cam_basis := camera.global_transform.basis
	var forward := Vector3(-cam_basis.z.x, 0.0, -cam_basis.z.z)
	var right := Vector3(cam_basis.x.x, 0.0, cam_basis.x.z)
	if forward.length() > 0.001:
		forward = forward.normalized()
	else:
		forward = Vector3.ZERO
	if right.length() > 0.001:
		right = right.normalized()
	else:
		right = Vector3.ZERO
	return {"forward": forward, "right": right}

func _get_aim_flat_direction() -> Vector3:
	return _get_camera_flat_axes().forward


func _is_pointer_over_touch_ui() -> bool:
	if hud == null or not hud.has_method("is_pointer_on_controls"):
		return false
	return hud.is_pointer_on_controls(get_viewport().get_mouse_position())


func try_jump() -> void:
	if not GameManager.is_playing() or driving_car:
		return
	_jump_requested = true


func set_touch_move(direction: Vector2) -> void:
	_touch_move = direction


func get_touch_move() -> Vector2:
	return _touch_move


func is_driving() -> bool:
	return driving_car != null


func enter_vehicle(car: Node3D) -> void:
	driving_car = car
	_set_body_hidden(true)
	global_position = car.global_position + Vector3(0, 0.85, 0)
	global_rotation.y = car.global_rotation.y
	if spring_arm:
		spring_arm.spring_length = DRIVE_CAMERA_DISTANCE
	if hud and hud.has_method("set_driving_mode"):
		hud.set_driving_mode(true)


func exit_vehicle(eject_pos: Vector3, preferred_forward: Vector3 = Vector3.ZERO) -> void:
	driving_car = null
	_touch_move = Vector2.ZERO
	_touch_look = Vector2.ZERO
	velocity = Vector3.ZERO
	_set_body_hidden(false)
	global_position = eject_pos
	if spring_arm:
		spring_arm.spring_length = CAMERA_DISTANCE
	_orient_camera_toward_airport(preferred_forward, 0.22)
	if hud and hud.has_method("set_driving_mode"):
		hud.set_driving_mode(false)
	if hud and hud.has_method("hide_prompt"):
		hud.hide_prompt()


func _airport_flat_direction() -> Vector3:
	var to_airport := Vector3(0.0, 0.0, StreetConstants.AIRPORT_Z - global_position.z)
	if to_airport.length() > 0.5:
		return to_airport.normalized()
	return Vector3(0.0, 0.0, 1.0)


func _orient_camera_toward_airport(
	preferred_forward: Vector3 = Vector3.ZERO,
	look_back_blend: float = 0.22
) -> void:
	var airport_dir := _airport_flat_direction()
	var cam_axes := _get_camera_flat_axes()
	var current_forward: Vector3 = cam_axes.forward
	if current_forward.length() < 0.001:
		current_forward = airport_dir

	var hint := preferred_forward
	hint.y = 0.0
	if hint.length() > 0.001 and hint.normalized().dot(airport_dir) > 0.0:
		airport_dir = hint.normalized()

	var target_forward := current_forward.lerp(airport_dir, 1.0 - look_back_blend).normalized()
	_apply_camera_flat_forward(target_forward)
	cam_x_rotation = lerpf(cam_x_rotation, deg_to_rad(14.0), 0.65)
	_clamp_camera_angles()
	global_rotation.y = atan2(target_forward.x, target_forward.z)
	if player_model:
		player_model.rotation.y = atan2(target_forward.x, target_forward.z)


func _apply_camera_flat_forward(flat_forward: Vector3) -> void:
	flat_forward.y = 0.0
	if flat_forward.length() < 0.001:
		return
	flat_forward = flat_forward.normalized()

	var best_yaw := camera_y_rotation
	var best_err := INF
	for step in 72:
		var test_yaw := lerpf(-PI, PI, step / 71.0)
		camera_root.rotation.y = test_yaw
		camera_root.rotation.x = 0.0
		var step_axes := _get_camera_flat_axes()
		var fwd: Vector3 = step_axes.forward
		var err := fwd.distance_squared_to(flat_forward)
		if err < best_err:
			best_err = err
			best_yaw = test_yaw
	camera_y_rotation = best_yaw


func _set_body_hidden(hidden: bool) -> void:
	if player_model:
		player_model.visible = not hidden
	if mesh:
		mesh.visible = not hidden and not _character_model_loaded
	if weapon_holder:
		weapon_holder.visible = false
	var body_col := get_node_or_null("CollisionShape3D") as CollisionShape3D
	if body_col:
		body_col.disabled = hidden
	if hidden:
		collision_layer = 0
	else:
		collision_layer = StreetConstants.PLAYER_COLLISION_LAYER


func _update_driving(delta: float) -> void:
	global_position = driving_car.global_position + Vector3(0, 0.85, 0)
	global_rotation.y = driving_car.global_rotation.y
	velocity = Vector3.ZERO
	_apply_touch_look(delta)
	_clamp_camera_angles()
	_update_interact_ray()
	_update_interact_prompt()
	AudioManager.update_airport_drone(global_position.z)


func set_touch_look(direction: Vector2) -> void:
	_touch_look = direction


func apply_touch_aim_drag(relative: Vector2) -> void:
	if not GameManager.is_playing():
		return
	var sens := TOUCH_LOOK_SENS * GameSettings.mouse_sensitivity
	camera_y_rotation -= relative.x * sens
	cam_x_rotation += relative.y * sens
	_clamp_camera_angles()


func _apply_touch_look(delta: float) -> void:
	if not GameManager.is_playing() or _touch_look.length() < 0.05:
		return
	var speed := TOUCH_LOOK_SPEED * GameSettings.mouse_sensitivity * 60.0 * delta
	camera_y_rotation -= _touch_look.x * speed
	cam_x_rotation += _touch_look.y * speed
	_clamp_camera_angles()


func _clamp_camera_angles() -> void:
	cam_x_rotation = clamp(cam_x_rotation, deg_to_rad(-40), deg_to_rad(60))
	camera_root.rotation.y = camera_y_rotation
	camera_root.rotation.x = -cam_x_rotation

func _face_aim_immediately() -> void:
	var aim_dir := _get_aim_flat_direction()
	if aim_dir.length() < 0.001:
		return
	player_model.rotation.y = atan2(aim_dir.x, aim_dir.z)

func _apply_model_yaw(flat_dir: Vector3, delta: float, turn_speed: float = ROTATION_SPEED) -> void:
	var dir := Vector3(flat_dir.x, 0.0, flat_dir.z)
	if dir.length() < 0.001:
		return
	dir = dir.normalized()
	var target_yaw := atan2(dir.x, dir.z)
	player_model.rotation.y = lerp_angle(
		player_model.rotation.y, target_yaw, turn_speed * delta
	)

func _get_visual_forward() -> Vector3:
	# Mixamo Ely front = PlayerModel local +Z (matches atan2 yaw, no mesh offset).
	var forward := player_model.global_transform.basis.z
	forward.y = 0.0
	if forward.length() > 0.001:
		return forward.normalized()
	return Vector3.ZERO

func _update_movement_debug() -> void:
	if not movement_debug or hud == null or not hud.has_method("update_movement_debug"):
		return
	var horiz := Vector2(velocity.x, velocity.z)
	var vel_dir := Vector3(horiz.x, 0.0, horiz.y)
	if vel_dir.length() > 0.05:
		vel_dir = vel_dir.normalized()
	else:
		vel_dir = Vector3.ZERO
	var model_forward := _get_visual_forward()
	var dot := 0.0
	if vel_dir != Vector3.ZERO and model_forward.length() > 0.001:
		dot = vel_dir.dot(model_forward)
	var status := "idle"
	if vel_dir != Vector3.ZERO:
		status = "aligned" if dot > 0.5 else ("moonwalk" if dot < -0.5 else "sideways")
	hud.update_movement_debug(
		rad_to_deg(player_model.rotation.y),
		horiz.length(),
		dot,
		status
	)

func _update_interact_ray() -> void:
	interact_ray.global_transform = camera.global_transform
	interact_ray.target_position = Vector3(0, 0, -INTERACT_RANGE)
	interact_ray.force_raycast_update()

func _update_interact_prompt() -> void:
	if not hud:
		return
	var target := _resolve_interact_target()
	if target:
		if target.has_method("get_interact_prompt"):
			var prompt_text: String = target.get_interact_prompt()
			if prompt_text.is_empty():
				hud.hide_prompt()
			else:
				hud.show_prompt(prompt_text)
		else:
			hud.show_prompt("Press E to interact")
	else:
		hud.hide_prompt()

func _raycast_zombie_hit(origin: Vector3, direction: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * SHOOT_RANGE)
	query.collision_mask = StreetConstants.ZOMBIE_COLLISION_LAYER
	query.collide_with_areas = true
	query.collide_with_bodies = true
	query.hit_from_inside = true
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(query)


func _zombie_from_ray(hit: Dictionary) -> Node:
	if hit.is_empty():
		return null
	var node: Node = hit.collider as Node
	while node:
		if node.is_in_group("zombie") and node.has_method("take_damage"):
			return node
		node = node.get_parent()
	return null


func _find_zombie_in_aim_cone(origin: Vector3, direction: Vector3) -> Node:
	var best: Node = null
	var best_angle := AIM_ASSIST_DEGREES
	for z in get_tree().get_nodes_in_group("zombie"):
		if not z is Node3D or not z.has_method("take_damage"):
			continue
		var zombie := z as Node3D
		if zombie.get("is_dead") == true:
			continue
		var chest := zombie.global_position + Vector3(0, 1.0, 0)
		var to_target := chest - origin
		var dist := to_target.length()
		if dist > SHOOT_RANGE or dist < 0.4:
			continue
		var angle := rad_to_deg(direction.angle_to(to_target.normalized()))
		if angle < best_angle:
			best_angle = angle
			best = zombie
	return best


func _resolve_shoot_target(aim_dir: Vector3) -> Node:
	var viewport := get_viewport()
	var screen_center := viewport.get_visible_rect().size * 0.5
	var origins: Array[Vector3] = [
		camera.project_ray_origin(screen_center),
		global_position + Vector3(0, 1.45, 0),
		global_position + Vector3(0, 1.0, 0),
	]
	for origin in origins:
		var zombie := _zombie_from_ray(_raycast_zombie_hit(origin, aim_dir))
		if zombie:
			return zombie
	return _find_zombie_in_aim_cone(origins[0], aim_dir)


func _get_interactable(collider: Object) -> Node:
	var node := collider as Node
	while node:
		if node.has_method("interact"):
			return node
		node = node.get_parent()
	return null


func _is_interactable_valid(node: Node) -> bool:
	if node == null or not node.has_method("interact"):
		return false
	if node.get("collected") == true:
		return false
	if node.get("is_dead") == true:
		return false
	if node.is_in_group("survivor") and node.get("is_rescued") == true:
		return false
	return true


func _find_nearby_interactable() -> Node:
	var cam_axes := _get_camera_flat_axes()
	var cam_forward: Vector3 = cam_axes.forward
	if cam_forward.length() < 0.001:
		return null

	var best: Node = null
	var best_score := INF
	for node in get_tree().get_nodes_in_group("interactable"):
		if not node is Node3D or not _is_interactable_valid(node):
			continue
		var target := node as Node3D
		var aim_point := target.global_position + Vector3(0, 0.45, 0)
		var offset := aim_point - global_position
		var dist := offset.length()
		if dist > INTERACT_RANGE:
			continue
		var flat := Vector3(offset.x, 0.0, offset.z)
		if flat.length() < 0.15:
			flat = cam_forward
		var angle := rad_to_deg(cam_forward.angle_to(flat.normalized()))
		if angle > INTERACT_CONE_DEGREES:
			continue
		var score := dist + angle * 0.04
		if score < best_score:
			best_score = score
			best = node
	return best


func _resolve_interact_target() -> Node:
	_update_interact_ray()
	if interact_ray.is_colliding():
		var hit := _get_interactable(interact_ray.get_collider())
		if _is_interactable_valid(hit):
			return hit
	return _find_nearby_interactable()

func shoot_weapon() -> void:
	if not can_attack or not GameManager.is_playing() or driving_car:
		return
	can_attack = false
	_aim_snap_timer = AIM_SNAP_TIME
	_face_aim_immediately()

	if pipe_weapon and pipe_weapon.has_method("fire"):
		pipe_weapon.fire()
	if hud and hud.has_method("play_gun_recoil"):
		hud.play_gun_recoil()
	if hud and hud.has_method("set_gun_cooldown"):
		hud.set_gun_cooldown(false)

	var viewport := get_viewport()
	var screen_center := viewport.get_visible_rect().size * 0.5
	var direction := camera.project_ray_normal(screen_center).normalized()
	var zombie_target := _resolve_shoot_target(direction)
	var hit_zombie := false
	if zombie_target:
		zombie_target.take_damage(SHOOT_DAMAGE, direction)
		hit_zombie = true

	if hit_zombie:
		AudioManager.play_sfx("hit", randf_range(0.95, 1.05), -4.0)
		if hud and hud.has_method("flash_screen"):
			hud.flash_screen(Color(1, 0.35, 0.1, 0.12))
	else:
		AudioManager.play_sfx("miss", randf_range(0.95, 1.05), -12.0)

	await get_tree().create_timer(FIRE_COOLDOWN).timeout
	can_attack = true
	if hud and hud.has_method("set_gun_cooldown"):
		hud.set_gun_cooldown(true)


func try_interact() -> void:
	if not GameManager.is_playing():
		return
	var target := _resolve_interact_target()
	if target:
		target.interact()

func _load_model() -> void:
	var scene: PackedScene = load(PLAYER_MODEL_PATH) as PackedScene
	if scene == null:
		push_warning("player.gd: Could not load " + PLAYER_MODEL_PATH)
		return

	var model := scene.instantiate() as Node3D
	if model == null:
		push_warning("player.gd: Failed to instance player model")
		return

	model.name = "CharacterMesh"
	$PlayerModel.add_child(model)
	_character_model_loaded = true
	mesh.visible = false
	print("Loaded player model from: ", PLAYER_MODEL_PATH)
	_setup_weapon_mount()

	var ap := $PlayerModel/AnimationPlayer as AnimationPlayer
	if ap == null:
		push_warning("player.gd: AnimationPlayer missing under PlayerModel")
		return

	ap.root_node = ap.get_path_to(model)

	_try_merge_anim(ap, "idle", ["Rifle Aiming Idle.fbx", "rifle aiming idle.fbx"])
	_try_merge_anim(ap, "walk", ["walking.fbx", "Walking.fbx"])
	_try_merge_anim(ap, "run", ["rifle run.fbx", "Rifle Run.fbx"])

func _setup_anim_player() -> void:
	anim_player = _find_animation_player(self)
	if anim_player == null:
		push_warning("player.gd: No AnimationPlayer found in player scene")
		return

	anim_walk = ""
	anim_idle = ""
	for anim_name in _list_all_animations(anim_player):
		var lower := anim_name.to_lower()
		if anim_walk == "" and lower.contains("walk"):
			anim_walk = anim_name
		if anim_idle == "" and lower.contains("idle"):
			anim_idle = anim_name

	print("Using idle: ", anim_idle, " | walk: ", anim_walk)

	if anim_idle != "":
		anim_player.play(anim_idle)

func _update_animation(horizontal_vel: Vector2) -> void:
	if anim_player == null:
		return
	var is_moving := horizontal_vel.length() > 0.2
	if is_moving:
		if anim_walk != "" and anim_player.current_animation != anim_walk:
			anim_player.play(anim_walk)
	else:
		if anim_idle != "" and anim_player.current_animation != anim_idle:
			anim_player.play(anim_idle)

func _setup_weapon_mount() -> void:
	if weapon_holder == null:
		return
	# On-screen gun HUD handles visuals; hide the 3D mesh to avoid confusion.
	weapon_holder.visible = false

func _try_merge_anim(ap: AnimationPlayer, dest_name: String, file_candidates: Array[String]) -> void:
	for file_name in file_candidates:
		var full_path := PLAYER_ANIM_DIR + file_name
		if ResourceLoader.exists(full_path):
			_merge_first_animation(ap, full_path, dest_name)
			return
	push_warning("player.gd: no animation file found for '%s'" % dest_name)

func _list_all_animations(ap: AnimationPlayer) -> Array[String]:
	var names: Array[String] = []
	if ap == null:
		return names
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib == null:
			continue
		for anim_name in lib.get_animation_list():
			names.append(anim_name)
	return names

func _merge_first_animation(ap: AnimationPlayer, source_fbx_path: String, dest_anim_name: String) -> void:
	if ap == null or ap.has_animation(dest_anim_name):
		return
	var src_scene: PackedScene = load(source_fbx_path) as PackedScene
	if src_scene == null:
		return
	var src_inst := src_scene.instantiate()
	var src_ap := _find_animation_player(src_inst)
	if src_ap == null:
		src_inst.queue_free()
		return
	var anim_res := _get_first_animation(src_ap)
	if anim_res == null:
		src_inst.queue_free()
		return
	var lib := _get_or_create_library(ap)
	lib.add_animation(dest_anim_name, anim_res)
	src_inst.queue_free()

func _get_first_animation(ap: AnimationPlayer) -> Animation:
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib == null:
			continue
		var names := lib.get_animation_list()
		if not names.is_empty():
			return lib.get_animation(names[0])
	return null

func _find_animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var result := _find_animation_player(child)
		if result:
			return result
	return null

func _get_or_create_library(ap: AnimationPlayer) -> AnimationLibrary:
	var lib := ap.get_animation_library("")
	if lib == null:
		lib = AnimationLibrary.new()
		ap.add_animation_library("", lib)
	return lib
