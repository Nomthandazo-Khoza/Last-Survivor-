extends Node

const CATALINA_GLB := "res://addons/godot_aerodynamic_physics/demo/aircraft_examples/catalina/catalina.glb"

var _playing := false
var _engine_player: AudioStreamPlayer
var _departure_camera: Camera3D = null
var _previous_camera: Camera3D = null

func play() -> void:
	if _playing:
		return
	_playing = true
	await _run_sequence()
	_playing = false
	GameManager.win_game()

func _run_sequence() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

	var plane := get_tree().get_first_node_in_group("rescue_plane") as Node3D
	if plane:
		_open_plane_door(plane)
		_pulse_plane_lights(plane)

	GameManager.show_story_beat(
		"MARCUS",
		"Everybody aboard. Strap in — this is the last flight out of Harven.",
		4.0
	)
	await get_tree().create_timer(2.0).timeout

	GameManager.show_story_beat(
		"PILOT",
		"Cabin secure. Engines hot. Hold on!",
		3.5
	)
	await get_tree().create_timer(1.5).timeout

	AudioManager.stop_level_audio()
	_start_engine_sound()
	_shake_plane(plane)
	await _play_departure_cinematic(plane)

	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("fade_to_black"):
		await hud.fade_to_black(1.2)

	await get_tree().create_timer(0.6).timeout
	_stop_engine_sound()
	_restore_camera()
	if hud and hud.has_method("clear_screen_fade"):
		hud.clear_screen_fade()

func _play_departure_cinematic(plane: Node3D) -> void:
	if plane == null:
		await get_tree().create_timer(2.0).timeout
		return

	_setup_departure_camera(plane)
	_spawn_background_departure_plane(plane)

	var start_pos := plane.global_position
	var start_rot := plane.global_rotation_degrees
	var takeoff := create_tween().set_parallel(true)
	takeoff.tween_property(plane, "global_position:z", start_pos.z + 55.0, 5.5).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	takeoff.tween_property(plane, "global_position:y", start_pos.y + 22.0, 5.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	takeoff.tween_property(plane, "rotation_degrees:x", start_rot.x - 14.0, 4.5)
	takeoff.tween_property(plane, "rotation_degrees:y", start_rot.y, 5.5)

	if _departure_camera:
		var cam_tween := create_tween().set_parallel(true)
		var cam_start := _departure_camera.global_position
		cam_tween.tween_property(
			_departure_camera,
			"global_position",
			cam_start + Vector3(-4.0, 10.0, 24.0),
			5.5
		)
		cam_tween.tween_property(_departure_camera, "rotation_degrees:x", -18.0, 4.0)

	await takeoff.finished
	await get_tree().create_timer(0.8).timeout

func _setup_departure_camera(plane: Node3D) -> void:
	_previous_camera = get_viewport().get_camera_3d()
	_departure_camera = Camera3D.new()
	_departure_camera.name = "DepartureCamera"
	_departure_camera.fov = 62.0
	_departure_camera.current = true
	get_tree().get_root().add_child(_departure_camera)

	var focus := plane.global_position + Vector3(0, 4.0, 0)
	_departure_camera.global_position = plane.global_position + Vector3(16.0, 7.0, -14.0)
	_departure_camera.look_at(focus, Vector3.UP)

func _restore_camera() -> void:
	if _departure_camera and is_instance_valid(_departure_camera):
		_departure_camera.queue_free()
		_departure_camera = null
	if _previous_camera and is_instance_valid(_previous_camera):
		_previous_camera.current = true
	_previous_camera = null

func _spawn_background_departure_plane(main_plane: Node3D) -> void:
	if not ResourceLoader.exists(CATALINA_GLB):
		return
	var scene: PackedScene = load(CATALINA_GLB) as PackedScene
	if scene == null:
		return
	var extra := scene.instantiate() as Node3D
	if extra == null:
		return
	extra.name = "DepartingPlaneBackground"
	extra.scale = Vector3(1.6, 1.6, 1.6)
	extra.rotation_degrees = Vector3(0, 180, 0)
	var main_pos := main_plane.global_position
	extra.global_position = main_pos + Vector3(-24.0, 1.0, 18.0)
	get_tree().get_root().add_child(extra)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(extra, "global_position:z", extra.global_position.z + 70.0, 6.0)
	tween.tween_property(extra, "global_position:y", extra.global_position.y + 28.0, 6.0)
	tween.tween_property(extra, "rotation_degrees:x", -18.0, 5.0)
	tween.finished.connect(extra.queue_free)

func _open_plane_door(plane: Node3D) -> void:
	var door_body := plane.get_node_or_null("PlaneDoor")
	if door_body == null:
		return
	for child in door_body.get_children():
		if child is MeshInstance3D:
			var mat := (child as MeshInstance3D).material_override as StandardMaterial3D
			if mat == null:
				continue
			var tween := create_tween()
			tween.tween_property(mat, "emission_energy_multiplier", 2.2, 0.6)
			return

func _pulse_plane_lights(plane: Node3D) -> void:
	for child in plane.get_children():
		if child is OmniLight3D:
			var light := child as OmniLight3D
			var tween := create_tween()
			tween.tween_property(light, "light_energy", 5.0, 0.5)
			tween.tween_property(light, "light_energy", 3.0, 0.35)

	var beacon := plane.get_node_or_null("BeaconLight") as OmniLight3D
	if beacon:
		var blink := create_tween().set_loops(4)
		blink.tween_property(beacon, "light_energy", 4.5, 0.2)
		blink.tween_property(beacon, "light_energy", 1.0, 0.2)

func _shake_plane(plane: Node3D) -> void:
	if plane == null:
		return
	var start_y := plane.position.y
	var tween := create_tween()
	for i in range(6):
		var offset := 0.04 if i % 2 == 0 else -0.02
		tween.tween_property(plane, "position:y", start_y + offset, 0.12)
	tween.tween_property(plane, "position:y", start_y, 0.2)

func _start_engine_sound() -> void:
	var stream: AudioStream = load("res://assets/audio/music/airport_drone.wav") as AudioStream
	if stream == null:
		return
	_engine_player = AudioStreamPlayer.new()
	_engine_player.bus = "Ambient"
	_engine_player.volume_db = -2.0
	if stream is AudioStreamWAV:
		var wav := (stream as AudioStreamWAV).duplicate() as AudioStreamWAV
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		_engine_player.stream = wav
	else:
		_engine_player.stream = stream
	add_child(_engine_player)
	_engine_player.play()
	var ramp := create_tween()
	ramp.tween_property(_engine_player, "volume_db", 2.0, 1.2)

func _stop_engine_sound() -> void:
	if _engine_player and is_instance_valid(_engine_player):
		_engine_player.stop()
		_engine_player.queue_free()
		_engine_player = null
