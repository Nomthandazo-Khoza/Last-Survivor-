extends CharacterBody3D

# Mixamo FBX visuals + patrol / chase / attack AI

const SPEED := 1.8
const CHASE_SPEED := 3.5
const GRAVITY := -9.8
const DETECT_RANGE := 8.5
const ATTACK_RANGE := 1.35
const ATTACK_DAMAGE := 6
const SURVIVOR_ATTACK_DAMAGE := 10
const ATTACK_COOLDOWN := 2.6
const SEPARATION_DISTANCE := 2.8
const SEPARATION_STRENGTH := 1.4

const NORMAL_HEALTH := 60.0
const GORE_PIECE_COUNT := 14
const GORE_LIFETIME := 4.5

var health := NORMAL_HEALTH
var is_boss := false
var chase_speed := CHASE_SPEED
var attack_damage := ATTACK_DAMAGE
var player: Node3D = null
var chase_target: Node3D = null
var game_manager = null
var state := "PATROL"
var _prev_state := "PATROL"
var attack_timer := 0.0
var is_dead := false

var anim_player: AnimationPlayer
var walk_animation_name := ""
var idle_animation_name := ""
var attack_animation_name := ""
var death_animation_name := ""
var current_anim := ""

var patrol_points: Array[Vector3] = []
var patrol_index := 0
var visibility_fill_light_enabled := true
var modulate := Color(1, 1, 1, 1)
var _last_hit_direction := Vector3.FORWARD

func _ready() -> void:
	add_to_group("zombie")
	game_manager = get_node("/root/GameManager")
	player = get_tree().get_first_node_in_group("player")
	collision_layer = StreetConstants.ZOMBIE_COLLISION_LAYER
	collision_mask = 1
	_build_collision()
	_build_hurtbox()
	_load_model()
	call_deferred("_setup_patrol")
	print("Zombie ready at ", global_position)
	visible = true
	self.modulate = Color(1, 1, 1, 1)
	_ensure_render_visibility(self)

func configure_as_boss() -> void:
	is_boss = true
	add_to_group("boss")
	health = 200.0
	chase_speed = 4.5
	attack_damage = 12
	scale = Vector3(1.28, 1.28, 1.28)
	var label := Label3D.new()
	label.name = "BossLabel"
	label.text = "AIRPORT GUARD"
	label.font_size = 32
	label.modulate = Color(1.0, 0.15, 0.1)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.outline_size = 6
	label.outline_modulate = Color(0, 0, 0)
	label.position = Vector3(0, 2.6, 0)
	add_child(label)
	patrol_points = [
		Vector3(-5.0, 0.5, StreetConstants.BOSS_SPAWN_Z),
		Vector3(5.0, 0.5, StreetConstants.BOSS_SPAWN_Z),
		Vector3(0.0, 0.5, StreetConstants.BOSS_SPAWN_Z - 2.5),
	]
	patrol_index = 0

func _ensure_render_visibility(node: Node) -> void:
	if node is GeometryInstance3D:
		(node as GeometryInstance3D).visible = true
	for child in node.get_children():
		_ensure_render_visibility(child)

func _build_collision() -> void:
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 1.85
	cap.radius = 0.5
	col.shape = cap
	col.position.y = 0.9
	add_child(col)


func _build_hurtbox() -> void:
	var hurtbox := Area3D.new()
	hurtbox.name = "Hurtbox"
	hurtbox.collision_layer = StreetConstants.ZOMBIE_COLLISION_LAYER
	hurtbox.collision_mask = 0
	hurtbox.monitorable = true
	hurtbox.monitoring = false
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.height = 2.1
	cap.radius = 0.72
	col.shape = cap
	col.position.y = 1.05
	hurtbox.add_child(col)
	add_child(hurtbox)


func _load_model() -> void:
	# Your folder currently has lowercase FBX names + Zombiegirl mesh.
	var model_options: Array[Dictionary] = [
		{"path": "res://assets/zombie/Zombiegirl W Kurniawan.fbx", "scale": Vector3(1, 1, 1)},
		{"path": "res://assets/zombie/zombie walk.fbx", "scale": Vector3(0.01, 0.01, 0.01)},
	]

	var model: Node3D = null
	var loaded_from := ""
	for option in model_options:
		var scene: PackedScene = load(option["path"]) as PackedScene
		if scene == null:
			continue
		model = scene.instantiate() as Node3D
		if model == null:
			continue
		loaded_from = option["path"]
		model.name = "ZombieModel"
		model.position = Vector3.ZERO
		model.scale = option["scale"]
		break

	if model == null:
		push_error("zombie.gd: Could not load any zombie FBX model")
		_show_fallback_mesh()
		return

	add_child(model)
	model.visible = true
	_fit_model_scale(model)
	_hide_fallback_mesh()
	_ensure_visible_zombie_materials(model)
	_add_visibility_fill_light()
	print("Loaded zombie model from: ", loaded_from)

	anim_player = _find_animation_player(model)
	if anim_player == null:
		anim_player = AnimationPlayer.new()
		anim_player.name = "ZombieAnimations"
		model.add_child(anim_player)
		_get_or_create_library(anim_player)

	# DEBUG: print every clip name Godot imported on the base model.
	var walk_names := _list_animations(anim_player)
	print("ANIMS: ", anim_player.get_animation_list())
	print("Animations found: ", walk_names)

	# Merge first clip from each uploaded FBX into the main AnimationPlayer.
	_merge_first_animation("res://assets/zombie/zombie idle.fbx", "Zombie_Idle")
	_merge_first_animation("res://assets/zombie/zombie walk.fbx", "Zombie_Walk")
	_merge_first_animation("res://assets/zombie/zombie run.fbx", "Zombie_Walk")
	_merge_first_animation("res://assets/zombie/zombie attack.fbx", "Zombie_Attack")
	_merge_first_animation("res://assets/zombie/zombie neck bite.fbx", "Zombie_Attack")
	_merge_first_animation("res://assets/zombie/zombie biting.fbx", "Zombie_Attack")
	_merge_first_animation("res://assets/zombie/zombie death.fbx", "Zombie_Death")
	_merge_first_animation("res://assets/zombie/zombie dying.fbx", "Zombie_Death")

	var all_names := _list_animations(anim_player)
	_resolve_animation_names(all_names)
	_ensure_alias_from_source(walk_animation_name, "Zombie_Walk")
	_ensure_alias_from_source(idle_animation_name, "Zombie_Idle")
	_ensure_alias_from_source(attack_animation_name, "Zombie_Attack")
	_ensure_alias_from_source(death_animation_name, "Zombie_Death")

	walk_animation_name = _first_existing(["Zombie_Walk", walk_animation_name])
	idle_animation_name = _first_existing(["Zombie_Idle", idle_animation_name])
	attack_animation_name = _first_existing(["Zombie_Attack", attack_animation_name])
	death_animation_name = _first_existing(["Zombie_Death", death_animation_name])

	print("Zombie final animations: ", _list_animations(anim_player))

	if not idle_animation_name.is_empty():
		_play_anim(idle_animation_name)
	elif not walk_animation_name.is_empty():
		_play_anim(walk_animation_name)

func _show_fallback_mesh() -> void:
	if has_node("FallbackMesh"):
		get_node("FallbackMesh").visible = true
		return

	var root := Node3D.new()
	root.name = "FallbackMesh"

	var skin_mat := StandardMaterial3D.new()
	skin_mat.albedo_color = Color(0.45, 0.38, 0.28)
	skin_mat.roughness = 0.85
	skin_mat.metallic = 0.0

	var cloth_mat := StandardMaterial3D.new()
	cloth_mat.albedo_color = Color(0.25, 0.22, 0.18)
	cloth_mat.roughness = 0.92
	cloth_mat.metallic = 0.0

	var legs := MeshInstance3D.new()
	var legs_mesh := CapsuleMesh.new()
	legs_mesh.height = 0.9
	legs_mesh.radius = 0.32
	legs.mesh = legs_mesh
	legs.position.y = 0.55
	legs.material_override = skin_mat
	root.add_child(legs)

	var torso := MeshInstance3D.new()
	var torso_mesh := BoxMesh.new()
	torso_mesh.size = Vector3(0.52, 0.58, 0.3)
	torso.mesh = torso_mesh
	torso.position.y = 1.15
	torso.material_override = cloth_mat
	root.add_child(torso)

	var head := MeshInstance3D.new()
	var head_mesh := CapsuleMesh.new()
	head_mesh.height = 0.36
	head_mesh.radius = 0.18
	head.mesh = head_mesh
	head.position.y = 1.64
	head.material_override = skin_mat
	root.add_child(head)

	add_child(root)

func _hide_fallback_mesh() -> void:
	if has_node("FallbackMesh"):
		get_node("FallbackMesh").queue_free()

func _ensure_visible_zombie_materials(model: Node3D) -> void:
	for gi in _find_mesh_instances(model):
		if not (gi is MeshInstance3D):
			continue
		var mesh_instance := gi as MeshInstance3D
		if mesh_instance.mesh == null:
			continue

		var current_override := mesh_instance.material_override as StandardMaterial3D
		if current_override != null:
			var override_copy := current_override.duplicate() as StandardMaterial3D
			if override_copy != null and override_copy.albedo_color.get_luminance() < 0.09:
				override_copy.albedo_color = Color(0.45, 0.38, 0.28)
				override_copy.emission_enabled = false
				override_copy.roughness = maxf(override_copy.roughness, 0.82)
				mesh_instance.material_override = override_copy
			continue

		var surface_count := mesh_instance.mesh.get_surface_count()
		var has_any_surface_material := false
		var is_very_dark := false
		for s in surface_count:
			var surf_mat := mesh_instance.mesh.surface_get_material(s) as StandardMaterial3D
			if surf_mat == null:
				continue
			has_any_surface_material = true
			if surf_mat.albedo_color.get_luminance() < 0.09:
				is_very_dark = true
				break

		if not has_any_surface_material or is_very_dark:
			var fallback_mat := StandardMaterial3D.new()
			fallback_mat.albedo_color = Color(0.45, 0.38, 0.28)
			fallback_mat.roughness = 0.9
			fallback_mat.metallic = 0.02
			fallback_mat.emission_enabled = false
			mesh_instance.material_override = fallback_mat

func _add_visibility_fill_light() -> void:
	if not visibility_fill_light_enabled:
		return
	if has_node("ZombieVisibilityLight"):
		return

	var fill := OmniLight3D.new()
	fill.name = "ZombieVisibilityLight"
	fill.position = Vector3(0, 1.25, 0)
	fill.light_color = Color(0.62, 0.72, 0.62)
	fill.light_energy = 0.3
	fill.omni_range = 3.2
	fill.shadow_enabled = false
	add_child(fill)

func _list_animations(ap: AnimationPlayer) -> Array[String]:
	var names: Array[String] = []
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib == null:
			continue
		for anim_name in lib.get_animation_list():
			names.append(anim_name)
	return names

func _get_first_animation(ap: AnimationPlayer) -> Animation:
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib == null:
			continue
		var names := lib.get_animation_list()
		if not names.is_empty():
			return lib.get_animation(names[0])
	return null

func _merge_first_animation(source_fbx_path: String, dest_anim_name: String) -> void:
	if anim_player == null:
		return
	if anim_player.has_animation(dest_anim_name):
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

	var lib := _get_or_create_library(anim_player)
	lib.add_animation(dest_anim_name, anim_res)
	src_inst.queue_free()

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

func _register_animation_alias(ap: AnimationPlayer, target_name: String, keywords: Array[String]) -> void:
	var lib := _get_or_create_library(ap)
	if lib.has_animation(target_name):
		return
	var src_name := _find_animation_name(ap, keywords)
	if src_name.is_empty():
		return
	if src_name == target_name:
		return
	lib.add_animation(target_name, lib.get_animation(src_name))

func _find_animation_name(ap: AnimationPlayer, keywords: Array[String]) -> String:
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib == null:
			continue
		for anim_name in lib.get_animation_list():
			var lower := anim_name.to_lower()
			for kw in keywords:
				if lower.contains(str(kw)):
					return anim_name
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib and not lib.get_animation_list().is_empty():
			return lib.get_animation_list()[0]
	return ""

func _merge_animation(path: String, anim_name: String, keywords: Array[String]) -> void:
	var scene: PackedScene = load(path)
	if scene == null:
		push_warning("zombie.gd: Could not load " + path)
		return

	var inst := scene.instantiate()
	var other_ap := _find_animation_player(inst)
	if other_ap == null:
		inst.queue_free()
		return

	var src_name := _find_animation_name(other_ap, keywords)
	if src_name.is_empty():
		inst.queue_free()
		return

	var anim_res: Animation
	var found := false
	for lib_name in other_ap.get_animation_library_list():
		var src_lib := other_ap.get_animation_library(lib_name)
		if src_lib and src_lib.has_animation(src_name):
			anim_res = src_lib.get_animation(src_name)
			found = true
			break
	if not found:
		inst.queue_free()
		return

	var lib := _get_or_create_library(anim_player)
	if not lib.has_animation(anim_name):
		lib.add_animation(anim_name, anim_res)

	inst.queue_free()

func _fit_model_scale(model: Node3D) -> void:
	if not is_instance_valid(model):
		return
	model.scale = Vector3.ONE
	var height := _visual_height(model)
	print("Zombie model height at scale 1: ", height)

	# Aim for a human-like height in meters.
	var target_height := 1.75
	if height <= 0.001:
		push_warning("zombie.gd: Model height near zero — showing fallback mesh")
		# Don't hide the FBX model here; we still want to see if it imported,
		# and we can recover via scale clamping.
		model.visible = true
		model.scale = Vector3(10.0, 10.0, 10.0)
		return

	var s := target_height / height
	s = clampf(s, 0.01, 10.0) # Prevent accidental tiny or huge scaling.
	model.scale = Vector3(s, s, s)

func _visual_height(root: Node) -> float:
	var min_y := INF
	var max_y := -INF
	for gi: GeometryInstance3D in _find_mesh_instances(root):
		var aabb: AABB = gi.get_aabb()
		var xf: Transform3D = gi.global_transform
		for i in 8:
			var y: float = (xf * aabb.get_endpoint(i)).y
			min_y = minf(min_y, y)
			max_y = maxf(max_y, y)
	if max_y <= min_y:
		return 0.0
	return max_y - min_y

func _find_mesh_instances(node: Node) -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = []
	if node is GeometryInstance3D:
		out.append(node as GeometryInstance3D)
	for child in node.get_children():
		out.append_array(_find_mesh_instances(child))
	return out

func _debug_dump_model(root: Node) -> void:
	# Prints class-name counts so we can see what the imported FBX contains.
	var counts: Dictionary = {}
	var geometry_classes: Array[String] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		var c := n.get_class()
		counts[c] = counts.get(c, 0) + 1
		if n is GeometryInstance3D:
			geometry_classes.append(c)
		for ch in n.get_children():
			stack.append(ch)

	print("Zombie model class counts: ", counts)
	print("Zombie geometry node classes: ", geometry_classes)

func _play_anim(anim_name: String) -> void:
	if anim_player == null:
		return
	if anim_name.is_empty():
		return
	if current_anim == anim_name:
		return
	if not anim_player.has_animation(anim_name):
		return
	current_anim = anim_name
	anim_player.play(anim_name)

func _resolve_animation_names(all_anims: Array[String]) -> void:
	walk_animation_name = _pick_anim_by_keywords(all_anims, ["walk", "run"])
	idle_animation_name = _pick_anim_by_keywords(all_anims, ["idle"])
	attack_animation_name = _pick_anim_by_keywords(all_anims, ["attack", "bite", "hit"])
	death_animation_name = _pick_anim_by_keywords(all_anims, ["death", "dying", "die"])

func _pick_anim_by_keywords(all_anims: Array[String], keywords: Array[String]) -> String:
	for anim_name in all_anims:
		var lower := anim_name.to_lower()
		for kw in keywords:
			if lower.contains(kw.to_lower()):
				return anim_name
	return ""

func _find_animation_resource(ap: AnimationPlayer, anim_name: String) -> Animation:
	for lib_name in ap.get_animation_library_list():
		var lib := ap.get_animation_library(lib_name)
		if lib and lib.has_animation(anim_name):
			return lib.get_animation(anim_name)
	return null

func _ensure_alias_from_source(source_name: String, alias_name: String) -> void:
	if anim_player == null or source_name.is_empty():
		return
	if anim_player.has_animation(alias_name):
		return
	var anim_res := _find_animation_resource(anim_player, source_name)
	if anim_res == null:
		return
	var lib := _get_or_create_library(anim_player)
	lib.add_animation(alias_name, anim_res)

func _first_existing(candidates: Array[String]) -> String:
	for candidate_name in candidates:
		if not candidate_name.is_empty() and anim_player and anim_player.has_animation(candidate_name):
			return candidate_name
	return ""

func _setup_patrol() -> void:
	configure_street_patrol()

func configure_street_patrol() -> void:
	var p := global_position
	var phase := randf() * TAU
	var radius := randf_range(4.0, 7.0)
	patrol_points = [
		p + Vector3(cos(phase) * radius, 0.0, sin(phase) * radius),
		p + Vector3(cos(phase + PI * 0.5) * radius * 0.75, 0.0, sin(phase + PI * 0.5) * radius * 0.75),
		p + Vector3(cos(phase + PI) * radius, 0.0, sin(phase + PI) * radius),
		p + Vector3(cos(phase + PI * 1.5) * radius * 0.75, 0.0, sin(phase + PI * 1.5) * radius * 0.75),
	]
	patrol_index = randi() % patrol_points.size()

func _physics_process(delta: float) -> void:
	if game_manager and not game_manager.is_playing():
		return
	if is_dead:
		return

	if not player:
		player = get_tree().get_first_node_in_group("player")

	chase_target = _pick_chase_target()
	attack_timer -= delta

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	else:
		velocity.y = 0.0

	var dist := INF
	if chase_target:
		dist = global_position.distance_to(chase_target.global_position)

	match state:
		"PATROL":
			_do_patrol(delta)
			if anim_player:
				anim_player.speed_scale = 1.0
			if velocity.length() < 0.1 and not idle_animation_name.is_empty():
				_play_anim(idle_animation_name)
			elif not walk_animation_name.is_empty():
				_play_anim(walk_animation_name)
			if dist < DETECT_RANGE:
				state = "CHASE"
				if chase_target == player:
					_on_player_detected()
		"CHASE":
			_do_chase(delta)
			if anim_player:
				anim_player.speed_scale = 1.8
			if not walk_animation_name.is_empty():
				_play_anim(walk_animation_name)
			if dist < ATTACK_RANGE:
				state = "ATTACK"
			elif dist > DETECT_RANGE * 1.5:
				state = "PATROL"
		"ATTACK":
			_do_attack()
			if anim_player:
				anim_player.speed_scale = 1.0
			if not attack_animation_name.is_empty():
				_play_anim(attack_animation_name)
			if dist > ATTACK_RANGE:
				state = "CHASE"
		"STAGGER":
			velocity.x = lerp(velocity.x, 0.0, 0.15)
			velocity.z = lerp(velocity.z, 0.0, 0.15)

	_sync_chase_audio()
	move_and_slide()

func _sync_chase_audio() -> void:
	if _prev_state == state:
		return
	if state == "CHASE" and _prev_state != "CHASE":
		AudioManager.notify_chase_started()
	elif _prev_state == "CHASE" and state != "CHASE":
		AudioManager.notify_chase_ended()
	_prev_state = state

func _on_player_detected() -> void:
	print("Zombie detected player!")
	AudioManager.play_sfx("zombie_groan", randf_range(0.85, 1.15), -2.0)
	var hud = get_tree().get_root().get_node_or_null("Main/HUD")
	if hud:
		hud.show_prompt("WARNING: Zombie detected you!")

func _do_patrol(delta: float) -> void:
	if patrol_points.is_empty():
		return
	var target := patrol_points[patrol_index]
	var dir := target - global_position
	dir.y = 0.0
	if dir.length() < 0.6:
		patrol_index = (patrol_index + 1) % patrol_points.size()
		return
	dir = (dir.normalized() + _get_solo_separation() * SEPARATION_STRENGTH).normalized()
	velocity.x = dir.x * SPEED
	velocity.z = dir.z * SPEED
	_face_direction(dir, delta)

func _pick_chase_target() -> Node3D:
	var best: Node3D = null
	var best_dist := DETECT_RANGE
	if player:
		var player_dist := global_position.distance_to(player.global_position)
		if player_dist < best_dist:
			best = player
			best_dist = player_dist
	for node in get_tree().get_nodes_in_group("survivor"):
		if not node is Node3D or node == self:
			continue
		if not node.get("is_rescued") or node.get("is_dead"):
			continue
		var survivor_dist := global_position.distance_to((node as Node3D).global_position)
		if survivor_dist < best_dist:
			best = node as Node3D
			best_dist = survivor_dist
	return best

func _do_chase(delta: float) -> void:
	if not chase_target:
		return
	var dir := chase_target.global_position - global_position
	dir.y = 0.0
	dir = (dir.normalized() + _get_solo_separation() * SEPARATION_STRENGTH).normalized()
	velocity.x = dir.x * chase_speed
	velocity.z = dir.z * chase_speed
	_face_direction(dir, delta)

func _get_solo_separation() -> Vector3:
	var separation := Vector3.ZERO
	for other in get_tree().get_nodes_in_group("zombie"):
		if other == self or not is_instance_valid(other):
			continue
		if not other is Node3D:
			continue
		var offset: Vector3 = global_position - (other as Node3D).global_position
		offset.y = 0.0
		var dist: float = offset.length()
		if dist > 0.01 and dist < SEPARATION_DISTANCE:
			separation += offset.normalized() * (SEPARATION_DISTANCE - dist)
	if separation.length() > 0.01:
		return separation.normalized()
	return Vector3.ZERO

func _do_attack() -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if attack_timer > 0.0 or chase_target == null:
		return
	attack_timer = ATTACK_COOLDOWN
	AudioManager.play_sfx("zombie_attack", randf_range(0.9, 1.1), -4.0)
	if chase_target.is_in_group("survivor") and chase_target.has_method("take_damage"):
		chase_target.take_damage(SURVIVOR_ATTACK_DAMAGE)
	elif game_manager:
		game_manager.take_damage(attack_damage)

func _face_direction(dir: Vector3, delta: float) -> void:
	if dir.length() < 0.01:
		return
	var target_angle := atan2(dir.x, dir.z)
	rotation.y = lerp_angle(rotation.y, target_angle, delta * 6.0)

func take_damage(amount: float, hit_direction: Vector3 = Vector3.ZERO) -> void:
	if is_dead:
		return
	if hit_direction.length_squared() > 0.001:
		_last_hit_direction = hit_direction.normalized()
	health -= amount
	_play_hit_feedback()
	print("Zombie health: ", health)
	if health <= 0:
		die()


func _play_hit_feedback() -> void:
	var flash := create_tween()
	flash.tween_property(self, "modulate", Color(1.0, 0.35, 0.35), 0.05)
	flash.tween_property(self, "modulate", Color.WHITE, 0.12)


func die() -> void:
	if is_dead:
		return
	is_dead = true
	collision_layer = 0
	collision_mask = 0
	set_physics_process(false)
	if _prev_state == "CHASE":
		AudioManager.notify_chase_ended()
	if is_boss:
		GameManager.mark_boss_defeated()
	AudioManager.play_sfx("hit", randf_range(0.85, 1.0), 2.0)
	_splatter_into_pieces()
	print("Zombie splattered!")
	queue_free()


func _splatter_into_pieces() -> void:
	var parent := get_parent()
	if parent == null:
		return

	var origin := global_position + Vector3(0, 1.0, 0)
	var blast_dir := _last_hit_direction
	if blast_dir.length_squared() < 0.001:
		blast_dir = -global_transform.basis.z.normalized()

	var blood_mat := StandardMaterial3D.new()
	blood_mat.albedo_color = Color(0.42, 0.04, 0.04)
	blood_mat.roughness = 0.9

	var chunk_mat := StandardMaterial3D.new()
	chunk_mat.albedo_color = Color(0.28, 0.22, 0.18)
	chunk_mat.roughness = 0.85

	for i in GORE_PIECE_COUNT:
		var piece := RigidBody3D.new()
		piece.name = "GorePiece"
		piece.gravity_scale = 1.3
		piece.mass = randf_range(0.12, 0.5)
		piece.contact_monitor = false

		var mesh_inst := MeshInstance3D.new()
		if i % 3 == 0:
			var box := BoxMesh.new()
			box.size = Vector3(
				randf_range(0.14, 0.32),
				randf_range(0.14, 0.32),
				randf_range(0.14, 0.32)
			)
			mesh_inst.mesh = box
			mesh_inst.material_override = chunk_mat
		else:
			var sphere := SphereMesh.new()
			sphere.radius = randf_range(0.07, 0.16)
			sphere.height = sphere.radius * 2.0
			mesh_inst.mesh = sphere
			mesh_inst.material_override = blood_mat if i % 2 == 0 else chunk_mat
		piece.add_child(mesh_inst)

		var col := CollisionShape3D.new()
		var shape := SphereShape3D.new()
		shape.radius = randf_range(0.08, 0.14)
		col.shape = shape
		piece.add_child(col)

		piece.global_position = origin + Vector3(
			randf_range(-0.35, 0.35),
			randf_range(-0.15, 0.45),
			randf_range(-0.35, 0.35)
		)
		parent.add_child(piece)

		var spread := Vector3(
			randf_range(-1.0, 1.0),
			randf_range(0.3, 1.4),
			randf_range(-1.0, 1.0)
		).normalized()
		var impulse_dir := (blast_dir + spread * 0.75).normalized()
		piece.apply_central_impulse(impulse_dir * randf_range(5.0, 11.0))
		piece.apply_torque_impulse(
			Vector3(randf_range(-4.0, 4.0), randf_range(-4.0, 4.0), randf_range(-4.0, 4.0))
		)
		_cleanup_gore_piece(piece)


func _cleanup_gore_piece(piece: RigidBody3D) -> void:
	var timer := piece.get_tree().create_timer(GORE_LIFETIME)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(piece):
			piece.queue_free()
	)
