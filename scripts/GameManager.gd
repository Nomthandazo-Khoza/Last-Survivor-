extends Node

const BATTERIES_REQUIRED := 2
const MAX_PLAYER_HEALTH := 150.0
const DAMAGE_INVULN_TIME := 1.1
const OUT_OF_COMBAT_REGEN_DELAY := 5.0
const HEALTH_REGEN_PER_SECOND := 4.0
const SURVIVORS_REQUIRED := 2
const SURVIVORS_MAX := 3

enum MissionState { EXPLORE, HAS_KEYS, ESCAPE, WON }
enum DeathCause { UNKNOWN, TIMER, COMBAT, CAR }

var batteries_collected := 0
var switches_activated := []
var oxygen_time := 2700.0
var oxygen_running := false
var game_active := false
var player_health := MAX_PLAYER_HEALTH
var has_car_keys := false
var survivors_rescued := 0
var survivors_lost := 0
var mission_state := MissionState.EXPLORE
var time_remaining_at_win := 0.0
var airport_boss_defeated := false
var last_run_was_best := false
var player_name := "Marcus Cole"
var show_intro := false
var boarding_in_progress := false
var death_cause := DeathCause.UNKNOWN
var game_paused := false
var _damage_invuln_timer := 0.0
var _time_since_damage := 999.0

signal battery_collected
signal switch_activated(id)
signal game_won
signal game_over
signal player_damaged(amount)
signal health_changed(current_health)
signal player_died
signal mission_state_changed(state: MissionState)

var countdown_time: float:
	get:
		return oxygen_time
	set(value):
		oxygen_time = value

var countdown_active: bool:
	get:
		return oxygen_running
	set(value):
		oxygen_running = value

func _ready() -> void:
	reset_game_state()
	game_over.connect(_on_game_over)

func reset_game_state() -> void:
	batteries_collected = 0
	switches_activated.clear()
	oxygen_time = 2700.0
	oxygen_running = false
	game_active = false
	player_health = MAX_PLAYER_HEALTH
	has_car_keys = false
	survivors_rescued = 0
	survivors_lost = 0
	mission_state = MissionState.EXPLORE
	time_remaining_at_win = 0.0
	airport_boss_defeated = false
	last_run_was_best = false
	boarding_in_progress = false
	death_cause = DeathCause.UNKNOWN
	game_paused = false
	_damage_invuln_timer = 0.0
	_time_since_damage = 999.0

func is_playing() -> bool:
	return game_active and not game_paused and not boarding_in_progress

func start_game() -> void:
	game_active = true
	batteries_collected = 0
	switches_activated.clear()
	oxygen_time = 2700.0
	oxygen_running = true
	player_health = MAX_PLAYER_HEALTH
	survivors_rescued = 0
	survivors_lost = 0
	has_car_keys = false
	mission_state = MissionState.EXPLORE
	time_remaining_at_win = 0.0
	airport_boss_defeated = false
	last_run_was_best = false
	boarding_in_progress = false
	death_cause = DeathCause.UNKNOWN
	game_paused = false
	_damage_invuln_timer = 0.0
	_time_since_damage = 0.0
	call_deferred("refresh_objective")
	AudioManager.start_level_audio()
	call_deferred("_play_opening_radio")

func show_story_beat(speaker: String, text: String, duration: float = 5.0) -> void:
	var hud := get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("show_story_beat"):
		hud.show_story_beat(speaker, text, duration)

func _play_opening_radio() -> void:
	await get_tree().create_timer(1.2).timeout
	if not game_active:
		return
	show_story_beat(
		"RADIO",
		"Marcus Cole, do you copy? Last rescue plane leaves Harven Airport in 45 minutes. Find survivors, secure the sedan, and get north to the runway.",
		6.5
	)

func trigger_game_over() -> void:
	if not game_active:
		return
	emit_signal("game_over")
	_go_to_death_screen(DeathCause.TIMER)
	print("COUNTDOWN EXPIRED - Game Over")

func _on_game_over() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	get_tree().call_deferred("change_scene_to_file", "res://scenes/DeathScreen.tscn")

func try_begin_boarding() -> void:
	if boarding_in_progress:
		return
	if not game_active:
		return
	if not can_board_airport():
		var hud_block := get_tree().get_first_node_in_group("hud")
		if hud_block and hud_block.has_method("show_prompt"):
			hud_block.show_prompt("Defeat the AIRPORT GUARD before boarding!")
		return

	boarding_in_progress = true
	game_active = false
	oxygen_running = false
	time_remaining_at_win = oxygen_time

	var seq := get_tree().get_root().get_node_or_null("Main/BoardingSequence")
	if seq and seq.has_method("play"):
		seq.play()
	else:
		boarding_in_progress = false
		win_game()

func win_game() -> void:
	if not game_active and not boarding_in_progress:
		return
	boarding_in_progress = false
	game_active = false
	oxygen_running = false
	if time_remaining_at_win <= 0.0:
		time_remaining_at_win = oxygen_time
	mission_state = MissionState.WON
	last_run_was_best = RunSave.save_best(time_remaining_at_win, survivors_rescued)
	emit_signal("game_won")
	AudioManager.play_win_sting()
	print("MISSION COMPLETE")
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	# Replace the level so the HUD black fade (CanvasLayer 20) cannot cover the win UI.
	get_tree().change_scene_to_file("res://scenes/WinScreen.tscn")

func rescue_survivor() -> void:
	survivors_rescued += 1
	print("Survivors rescued: ", survivors_rescued)
	_update_survivor_hud()
	_update_mission_progress()
	var lines: Array[String] = [
		"Thank god you're here! Please — get us to the airport!",
		"I thought we were dead. Don't leave us behind!",
		"Marcus? The plane... we have to make it north!",
	]
	var idx := mini(survivors_rescued - 1, lines.size() - 1)
	show_story_beat("SURVIVOR", lines[idx])

func lose_survivor() -> void:
	survivors_lost += 1
	print("Survivors lost: ", survivors_lost)
	_update_survivor_hud()
	refresh_objective()
	var living := survivors_rescued - survivors_lost
	if living < SURVIVORS_REQUIRED:
		var need := SURVIVORS_REQUIRED - maxi(living, 0)
		show_story_beat(
			"RADIO",
			"Civilian down! We still need %d survivor%s for extraction — move!"
			% [need, "s" if need != 1 else ""],
			5.0
		)
	else:
		show_story_beat(
			"MARCUS",
			"We lost one. Stay sharp — the plane won't wait forever.",
			4.0
		)

func collect_battery() -> void:
	batteries_collected += 1
	print("Batteries: ", batteries_collected)
	emit_signal("battery_collected")

func activate_switch(id: String) -> void:
	if id not in switches_activated:
		switches_activated.append(id)
		print("Switches done: ", switches_activated)
		emit_signal("switch_activated", id)

func collect_car_keys() -> void:
	if has_car_keys:
		return
	has_car_keys = true
	var car = get_tree().get_first_node_in_group("car")
	if car and car.has_method("enable_keys"):
		car.enable_keys()
	_update_mission_progress()

func mark_boss_defeated() -> void:
	if airport_boss_defeated:
		return
	airport_boss_defeated = true
	refresh_objective()
	get_tree().call_group("airport_gate", "open_gate")
	show_story_beat(
		"RADIO",
		"Guard's down! Gate is opening — move! The last plane is on the runway!",
		5.5
	)

func can_board_airport() -> bool:
	return airport_boss_defeated

func add_time_bonus(seconds: float) -> void:
	if not game_active:
		return
	oxygen_time += seconds
	show_story_beat(
		"RADIO",
		"Emergency supplies secured. That buys us five more minutes on the clock.",
		4.5
	)

func on_player_entered_car() -> void:
	if mission_state == MissionState.WON:
		return
	if mission_state != MissionState.ESCAPE:
		mission_state = MissionState.ESCAPE
		emit_signal("mission_state_changed", mission_state)
		show_story_beat(
			"MARCUS",
			"Keys in the ignition. Stay straight at the junction — airport runway is north.",
			5.0
		)
	refresh_objective()

func get_mission_objective_text() -> String:
	match mission_state:
		MissionState.EXPLORE:
			if survivors_rescued < SURVIVORS_REQUIRED:
				return (
					"OBJECTIVE: Rescue %d/%d survivors — find the car keys"
					% [survivors_rescued, SURVIVORS_REQUIRED]
				)
			return "OBJECTIVE: Find the car keys — survivors secured"
		MissionState.HAS_KEYS:
			return (
				"OBJECTIVE: Reach the car (%d survivors) — then drive to the airport"
				% survivors_rescued
			)
		MissionState.ESCAPE:
			if not airport_boss_defeated:
				return "OBJECTIVE: Drive to the airport — defeat the guard at the gate!"
			return "OBJECTIVE: Drive to the airport before time runs out!"
		MissionState.WON:
			return "MISSION COMPLETE"
	if not airport_boss_defeated:
		return "OBJECTIVE: Reach the airport — clear the guard at the gate"
	return "OBJECTIVE: Reach the airport"

func get_mission_checklist() -> String:
	return (
		"CHECKLIST: %s Survivors  %s Keys  %s Car  %s Guard  %s Plane"
		% [
			_checklist_mark(survivors_rescued >= SURVIVORS_REQUIRED),
			_checklist_mark(has_car_keys),
			_checklist_mark(mission_state == MissionState.ESCAPE or mission_state == MissionState.WON),
			_checklist_mark(airport_boss_defeated),
			_checklist_mark(mission_state == MissionState.WON),
		]
	)

func _checklist_mark(done: bool) -> String:
	return "[✓]" if done else "[ ]"

func refresh_objective() -> void:
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("set_objective"):
		hud.set_objective(get_mission_objective_text())
	if hud and hud.has_method("update_mission_checklist"):
		hud.update_mission_checklist()

func _update_mission_progress() -> void:
	if mission_state == MissionState.WON:
		return
	if has_car_keys and mission_state == MissionState.EXPLORE:
		mission_state = MissionState.HAS_KEYS
		emit_signal("mission_state_changed", mission_state)
		if survivors_rescued < SURVIVORS_REQUIRED:
			var need := SURVIVORS_REQUIRED - survivors_rescued
			show_story_beat(
				"MARCUS",
				"Keys for the sedan. Rescue %d more survivor%s, then get everyone to the car."
				% [need, "s" if need != 1 else ""],
				5.0
			)
		else:
			show_story_beat(
				"MARCUS",
				"Keys secured. Get the survivors to the car — airport's straight north.",
				4.5
			)
	refresh_objective()

func _update_survivor_hud() -> void:
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("update_survivors"):
		hud.update_survivors(survivors_rescued)

func check_door_unlock() -> bool:
	return (
		batteries_collected >= BATTERIES_REQUIRED
		and "fuse_01" in switches_activated
		and "switch_01" in switches_activated
		and "switch_02" in switches_activated
	)

func take_damage(amount: int) -> void:
	if not game_active:
		return
	if _damage_invuln_timer > 0.0:
		return
	var reduced := maxi(int(round(float(amount) * 0.85)), 1)
	player_health -= reduced
	player_health = max(player_health, 0.0)
	_damage_invuln_timer = DAMAGE_INVULN_TIME
	_time_since_damage = 0.0
	emit_signal("player_damaged", reduced)
	emit_signal("health_changed", player_health)
	AudioManager.play_sfx("damage_grunt", randf_range(0.9, 1.05), -4.0)
	if player_health <= 0.0:
		emit_signal("player_died")
		_go_to_death_screen(DeathCause.COMBAT)

func heal_player(amount: int) -> void:
	player_health = min(player_health + amount, MAX_PLAYER_HEALTH)
	emit_signal("health_changed", player_health)
	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("update_health"):
		hud.update_health(player_health)

func _process(delta: float) -> void:
	if game_paused:
		return
	if _damage_invuln_timer > 0.0:
		_damage_invuln_timer = maxf(_damage_invuln_timer - delta, 0.0)
	if game_active:
		_time_since_damage += delta
		if (
			_time_since_damage >= OUT_OF_COMBAT_REGEN_DELAY
			and player_health < MAX_PLAYER_HEALTH
			and player_health > 0.0
		):
			var prev := player_health
			player_health = min(
				player_health + HEALTH_REGEN_PER_SECOND * delta,
				MAX_PLAYER_HEALTH
			)
			if int(player_health) != int(prev):
				emit_signal("health_changed", player_health)
	if oxygen_running and game_active:
		oxygen_time -= delta
		if oxygen_time <= 0.0:
			oxygen_time = 0.0
			_go_to_death_screen(DeathCause.TIMER)
			return

	var hud = get_tree().get_first_node_in_group("hud")
	if hud and hud.has_method("update_countdown"):
		hud.update_countdown(oxygen_time)

func die_from_car() -> void:
	if not game_active:
		return
	emit_signal("player_died")
	_go_to_death_screen(DeathCause.CAR)

func _go_to_death_screen(cause: DeathCause) -> void:
	death_cause = cause
	game_active = false
	oxygen_running = false
	boarding_in_progress = false
	AudioManager.stop_level_audio()
	AudioManager.play_death_sting()
	get_tree().change_scene_to_file("res://scenes/DeathScreen.tscn")
