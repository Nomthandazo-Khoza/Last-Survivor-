extends Node3D

const AirportApproachLaneScript := preload("res://scripts/level/airport_approach_lane.gd")

# Orchestrates level generation via scripts/level/* modules.
# City kit GLTFs: res://assets/city_kit/ — Import As Scene, collisions ON.

#
# Atmosphere presets (documentation)
# - Safe visibility: fog_density=0.045, fog_color=#151922, moon_light_energy=0.26
# - Horror preset:   fog_density=0.075, fog_color=#0b0e14, moon_light_energy=0.18
#

@export_range(0.001, 0.2, 0.005) var fog_density := 0.0015
@export var fog_color: Color = Color("#2a3340")
@export_range(0.1, 1.5, 0.05) var moon_light_energy := 0.95
@export_range(0.1, 0.8, 0.02) var ambient_darkness := 0.12
@export_enum("Night", "Dusk", "Overcast") var time_of_day: int = 0
@export var rain_enabled := false

var show_zombie_spawn_debug := false
var zombie_scene: PackedScene = preload("res://scenes/zombie.tscn")
var max_zombies := 6
var spawn_timer := 40.0


func _ready() -> void:
	StreetLayout.build_ground(self)
	StreetLayout.build_road_surface(self)
	StreetExtension.build_t_intersection(self)
	WayfindingSetup.build(self)
	StoryTriggers.build(self)
	BuildingSpawner.build_street_buildings(self)
	AirportApproachLaneScript.build(self)
	LootBuilding.build(self)
	StreetLayout.build_end_walls(self)
	# Far boundary is collision-only past the runway so the plane takeoff has room.
	LightingSetup.build(
		self,
		fog_density,
		fog_color,
		moon_light_energy,
		time_of_day,
		rain_enabled,
		ambient_darkness
	)
	StreetLayout.build_street_props(self)
	StreetLayout.build_abandoned_cars(self)
	AirportExit.build(self, _on_airport_reached)
	ZombieSpawner.spawn_initial(self, zombie_scene, show_zombie_spawn_debug)
	BossArena.build(self)
	ZombieSpawner.spawn_boss(self, zombie_scene)
	_position_player()
	call_deferred("_update_hud")


func _on_airport_reached(body: Node3D) -> void:
	if not GameManager.game_active:
		return
	if body.is_in_group("player"):
		_try_airport_win()
		return
	if body.is_in_group("car") and body.get("player_inside"):
		_try_airport_win()


func _try_airport_win() -> void:
	GameManager.try_begin_boarding()


func _process(delta: float) -> void:
	if not GameManager.is_playing():
		return
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		spawn_timer = 30.0
		if get_tree().get_nodes_in_group("zombie").size() < max_zombies:
			ZombieSpawner.spawn_wanderer(self, zombie_scene)


func _position_player() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.global_position = Vector3(
			0,
			StreetConstants.PLAYER_SPAWN_Y,
			StreetConstants.PLAYER_START_Z
		)


func _update_hud() -> void:
	GameManager.refresh_objective()
	var hud := get_node_or_null("../HUD")
	if hud and hud.has_method("update_survivors"):
		hud.update_survivors(GameManager.survivors_rescued)
