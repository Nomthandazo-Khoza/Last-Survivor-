class_name LightingSetup
extends Object

static func build(
	parent: Node3D,
	fog_density: float,
	fog_color: Color,
	moon_light_energy: float,
	time_of_day: int = 0,
	rain_enabled: bool = false,
	ambient_darkness: float = 0.35
) -> void:
	var preset := _time_preset(time_of_day, rain_enabled)
	var ambient_scale := lerpf(1.35, 0.85, clampf(ambient_darkness, 0.0, 1.0))
	var env_node := WorldEnvironment.new()
	env_node.name = "WorldEnvironment"
	var env := Environment.new()

	env.background_mode = Environment.BG_COLOR
	env.background_color = preset.bg_color.lerp(Color(0.12, 0.14, 0.2), 0.25)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = preset.ambient_color
	env.ambient_light_energy = preset.ambient_energy * ambient_scale
	env.fog_enabled = true
	# Depth fog keeps the far airport readable; exponential-only fog was washing out z=375.
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_density = fog_density * preset.fog_scale * 0.12
	env.fog_light_color = fog_color.lerp(preset.fog_tint, 0.15)
	env.fog_depth_begin = 200.0
	env.fog_depth_end = StreetConstants.AIRPORT_DISTANCE_M + 420.0
	env.fog_depth_curve = 0.18
	env.glow_enabled = true
	env.glow_intensity = 0.22
	env.tonemap_exposure = 1.15

	env_node.environment = env
	parent.add_child(env_node)

	var moon := DirectionalLight3D.new()
	moon.name = "MoonLight"
	moon.light_color = preset.moon_color
	moon.light_energy = maxf(moon_light_energy * preset.moon_scale, 0.75)
	moon.rotation_degrees = Vector3(-50, -25, 0)
	moon.shadow_enabled = true
	parent.add_child(moon)

	var fill := DirectionalLight3D.new()
	fill.name = "FillLight"
	fill.light_color = Color(0.72, 0.78, 0.95)
	fill.light_energy = 0.42
	fill.shadow_enabled = false
	fill.rotation_degrees = Vector3(-28, 140, 0)
	parent.add_child(fill)

	var light_z := StreetConstants.PLAYER_START_Z + 8.0
	while light_z <= StreetConstants.AIRPORT_Z + 20.0:
		for side_x in [-5.0, 0.0, 5.0]:
			var sl := OmniLight3D.new()
			sl.light_color = Color(0.95, 0.82, 0.55)
			sl.light_energy = 5.5 if side_x == 0.0 else 4.2
			sl.omni_range = 24.0 if side_x == 0.0 else 18.0
			sl.position = Vector3(side_x, 5.5, light_z)
			sl.shadow_enabled = false
			parent.add_child(sl)
		light_z += 12.0

	_add_runway_flood_lights(parent)
	_add_airport_approach_beacons(parent)

	if rain_enabled:
		var rain := CPUParticles3D.new()
		rain.name = "RainFX"
		rain.amount = 500
		rain.lifetime = 1.2
		rain.emitting = true
		rain.direction = Vector3(0.1, -1, 0.05)
		rain.spread = 8.0
		rain.gravity = Vector3(0, -12, 0)
		rain.initial_velocity_min = 10.0
		rain.initial_velocity_max = 14.0
		rain.scale_amount_min = 0.04
		rain.scale_amount_max = 0.08
		rain.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		rain.emission_box_extents = Vector3(24, 1, 48)
		rain.position = Vector3(0, 14, 0)
		parent.add_child(rain)


static func _add_runway_flood_lights(parent: Node3D) -> void:
	var runway_z := StreetConstants.AIRPORT_RUNWAY_START_Z
	while runway_z <= StreetConstants.AIRPORT_RUNWAY_END_Z + 6.0:
		for side_x in [-9.0, 9.0]:
			var flood := SpotLight3D.new()
			flood.light_color = Color(0.95, 0.9, 0.75)
			flood.light_energy = 6.0
			flood.spot_range = 42.0
			flood.spot_angle = 42.0
			flood.shadow_enabled = false
			flood.position = Vector3(side_x, 9.0, runway_z)
			flood.rotation_degrees = Vector3(-58, -90 if side_x < 0.0 else 90, 0)
			parent.add_child(flood)
		runway_z += 10.0

	var apron := OmniLight3D.new()
	apron.name = "RunwayApronLight"
	apron.light_color = Color(1.0, 0.92, 0.7)
	apron.light_energy = 9.0
	apron.omni_range = 90.0
	apron.position = Vector3(0, 8.0, StreetConstants.AIRPORT_PLANE_Z)
	parent.add_child(apron)


static func _add_airport_approach_beacons(parent: Node3D) -> void:
	var beacon_z := 280.0
	while beacon_z <= StreetConstants.AIRPORT_GATE_Z + 4.0:
		for side_x in [-14.0, 14.0]:
			var tower := MeshInstance3D.new()
			var tower_mesh := BoxMesh.new()
			tower_mesh.size = Vector3(0.35, 10.0, 0.35)
			tower.mesh = tower_mesh
			var tower_mat := StandardMaterial3D.new()
			tower_mat.albedo_color = Color(0.14, 0.15, 0.18)
			tower_mat.emission_enabled = true
			tower_mat.emission = Color(1.0, 0.55, 0.2)
			tower_mat.emission_energy_multiplier = 0.85
			tower.material_override = tower_mat
			tower.position = Vector3(side_x, 5.0, beacon_z)
			parent.add_child(tower)

			var beacon := OmniLight3D.new()
			beacon.light_color = Color(1.0, 0.72, 0.35)
			beacon.light_energy = 7.5
			beacon.omni_range = 55.0
			beacon.position = Vector3(side_x, 10.5, beacon_z)
			beacon.shadow_enabled = false
			parent.add_child(beacon)
		beacon_z += 22.0


static func _time_preset(time_of_day: int, rain_enabled: bool) -> Dictionary:
	match time_of_day:
		1: # Dusk
			return {
				"bg_color": Color(0.08, 0.05, 0.06),
				"ambient_color": Color(0.55, 0.38, 0.32),
				"ambient_energy": 0.42,
				"moon_color": Color(0.95, 0.55, 0.35),
				"moon_scale": 0.85,
				"fog_scale": 1.1,
				"fog_tint": Color(0.25, 0.14, 0.12),
			}
		2: # Overcast
			return {
				"bg_color": Color(0.05, 0.06, 0.08),
				"ambient_color": Color(0.42, 0.45, 0.5),
				"ambient_energy": 0.52,
				"moon_color": Color(0.75, 0.78, 0.85),
				"moon_scale": 0.65,
				"fog_scale": 1.25,
				"fog_tint": Color(0.18, 0.2, 0.24),
			}
		_: # Night
			var night := {
				"bg_color": Color(0.08, 0.09, 0.14),
				"ambient_color": Color(0.55, 0.58, 0.72),
				"ambient_energy": 0.72,
				"moon_color": Color(0.75, 0.78, 0.98),
				"moon_scale": 1.0,
				"fog_scale": 0.65,
				"fog_tint": Color(0.18, 0.2, 0.26),
			}
			if rain_enabled:
				night.fog_scale = 1.35
				night.ambient_energy = 0.38
			return night
