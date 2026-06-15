class_name ZombieSpawner
extends Object

const INITIAL_SPAWNS: Array[Vector3] = [
	Vector3(-10, 0.5, -10),
	Vector3(4, 0.5, -5),
	Vector3(-3, 0.5, 5),
	Vector3(6, 0.5, 10),
	Vector3(-5, 0.5, 15),
	Vector3(2, 0.5, 20),
	Vector3(-8, 0.5, 48),
	Vector3(7, 0.5, 88),
	Vector3(-6, 0.5, 128),
	Vector3(5, 0.5, 168),
	Vector3(-7, 0.5, 208),
	Vector3(6, 0.5, 248),
	Vector3(-8, 0.5, 288),
	Vector3(7, 0.5, 328),
]
const SPAWN_SIDES: Array[float] = [-10.0, 10.0]


static func spawn_initial(parent: Node3D, zombie_scene: PackedScene, show_debug: bool) -> void:
	if zombie_scene == null:
		push_warning("ZombieSpawner: zombie.tscn failed to load")
		return

	var marker_root: Node3D = parent
	if show_debug:
		var existing := parent.get_node_or_null("ZombieSpawnDebug")
		if existing:
			existing.queue_free()
		var debug_root := Node3D.new()
		debug_root.name = "ZombieSpawnDebug"
		parent.add_child(debug_root)
		marker_root = debug_root

	for i in INITIAL_SPAWNS.size():
		if show_debug:
			_add_spawn_marker(marker_root, INITIAL_SPAWNS[i], i + 1)

		var zombie: Node3D = zombie_scene.instantiate() as Node3D
		if zombie == null:
			push_warning("ZombieSpawner: failed to instance zombie at #%d" % (i + 1))
			continue
		zombie.name = "Zombie_%d" % (i + 1)
		zombie.position = INITIAL_SPAWNS[i]
		parent.add_child(zombie)
		_finalize_zombie(zombie)


static func spawn_boss(parent: Node3D, zombie_scene: PackedScene) -> void:
	if zombie_scene == null:
		return
	var boss: Node3D = zombie_scene.instantiate() as Node3D
	if boss == null:
		return
	boss.name = "AirportBoss"
	boss.position = Vector3(0, 0.5, StreetConstants.BOSS_SPAWN_Z)
	parent.add_child(boss)
	if boss.has_method("configure_as_boss"):
		boss.configure_as_boss()
	boss.visible = true
	if boss.has_method("_ensure_render_visibility"):
		boss.call("_ensure_render_visibility", boss)


static func spawn_wanderer(parent: Node3D, zombie_scene: PackedScene) -> void:
	if zombie_scene == null:
		return
	var z: Node3D = zombie_scene.instantiate() as Node3D
	if z == null:
		return
	var side: float = SPAWN_SIDES[randi() % 2]
	z.global_position = Vector3(
		side,
		0.5,
		randf_range(StreetConstants.PLAYER_START_Z + 8.0, StreetConstants.BOSS_SPAWN_Z - 12.0)
	)
	parent.add_child(z)
	_finalize_zombie(z)


static func _finalize_zombie(zombie: Node3D) -> void:
	zombie.visible = true
	if zombie.has_method("_ensure_render_visibility"):
		zombie.call("_ensure_render_visibility", zombie)
	if zombie.has_method("configure_street_patrol"):
		zombie.call_deferred("configure_street_patrol")


static func _add_spawn_marker(parent: Node3D, spawn_pos: Vector3, marker_index: int) -> void:
	var marker := MeshInstance3D.new()
	marker.name = "ZombieSpawnMarker_%d" % marker_index
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.18
	marker_mesh.height = 0.36
	marker.mesh = marker_mesh
	marker.position = spawn_pos + Vector3(0, 1.35, 0)
	marker.material_override = StreetMeshHelpers.make_material(
		Color(0.95, 0.18, 0.05),
		Color(1.0, 0.3, 0.1),
		0.7
	)
	parent.add_child(marker)
