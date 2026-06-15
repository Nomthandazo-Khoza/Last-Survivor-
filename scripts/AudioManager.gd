extends Node

const SFX_DIR := "res://assets/audio/sfx/"
const MUSIC_DIR := "res://assets/audio/music/"

const FOOTSTEP_INTERVAL := 0.42

var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_index := 0
var _music_player: AudioStreamPlayer
var _chase_player: AudioStreamPlayer
var _ambient_player: AudioStreamPlayer
var _streams: Dictionary = {}

var _chase_count := 0
var _current_music := ""
var _airport_active := false

func _ready() -> void:
	_setup_buses()
	GameSettings.load_settings()
	_load_streams()
	_create_players()

func _setup_buses() -> void:
	if AudioServer.bus_count <= 1:
		AudioServer.add_bus(1)
		AudioServer.set_bus_name(1, "Music")
		AudioServer.set_bus_send(1, "Master")
	if AudioServer.bus_count <= 2:
		AudioServer.add_bus(2)
		AudioServer.set_bus_name(2, "SFX")
		AudioServer.set_bus_send(2, "Master")
	if AudioServer.bus_count <= 3:
		AudioServer.add_bus(3)
		AudioServer.set_bus_name(3, "Ambient")
		AudioServer.set_bus_send(3, "Master")

	GameSettings.apply_audio()

func _load_streams() -> void:
	var sfx_files := {
		"footstep": "footstep.wav",
		"swing": "swing.wav",
		"gunshot": "gunshot.wav",
		"hit": "hit.wav",
		"miss": "miss.wav",
		"zombie_groan": "zombie_groan.wav",
		"zombie_attack": "zombie_attack.wav",
		"rescue": "rescue.wav",
		"pickup_keys": "pickup_keys.wav",
		"medkit": "medkit.wav",
		"damage_grunt": "damage_grunt.wav",
		"ui_click": "ui_click.wav",
		"win_sting": "win_sting.wav",
		"death_sting": "death_sting.wav",
	}
	for key in sfx_files:
		_streams[key] = load(SFX_DIR + sfx_files[key])

	var music_files := {
		"menu": "menu_loop.wav",
		"gameplay": "gameplay_loop.wav",
		"chase": "chase_layer.wav",
		"airport": "airport_drone.wav",
	}
	for key in music_files:
		_streams[key] = load(MUSIC_DIR + music_files[key])

func _create_players() -> void:
	for i in range(6):
		var player := AudioStreamPlayer.new()
		player.bus = "SFX"
		add_child(player)
		_sfx_players.append(player)

	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	_music_player.volume_db = -6.0
	add_child(_music_player)

	_chase_player = AudioStreamPlayer.new()
	_chase_player.bus = "Music"
	_chase_player.volume_db = -12.0
	add_child(_chase_player)

	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = "Ambient"
	_ambient_player.volume_db = -18.0
	add_child(_ambient_player)

func play_sfx(sfx_name: String, pitch_scale: float = 1.0, volume_db: float = 0.0) -> void:
	var stream: AudioStream = _streams.get(sfx_name)
	if stream == null:
		return
	var player := _sfx_players[_sfx_index]
	_sfx_index = (_sfx_index + 1) % _sfx_players.size()
	player.stream = stream
	player.pitch_scale = pitch_scale
	player.volume_db = volume_db
	player.play()

func play_ui_click() -> void:
	play_sfx("ui_click", randf_range(0.95, 1.05), -6.0)

func play_music(track_name: String, loop: bool = true) -> void:
	var stream: AudioStream = _streams.get(track_name)
	if stream == null:
		return
	if _current_music == track_name and _music_player.playing:
		return
	_current_music = track_name
	_music_player.stream = _loopable_stream(stream, loop)
	_music_player.play()

func stop_music() -> void:
	_music_player.stop()
	_chase_player.stop()
	_current_music = ""

func start_menu_audio() -> void:
	stop_level_audio()
	play_music("menu")

func start_level_audio() -> void:
	stop_music()
	play_music("gameplay")
	_start_airport_drone()
	_chase_count = 0
	_update_chase_layer()

func stop_level_audio() -> void:
	stop_music()
	_stop_airport_drone()

func _start_airport_drone() -> void:
	var stream: AudioStream = _streams.get("airport")
	if stream == null:
		return
	_ambient_player.stream = _loopable_stream(stream, true)
	_ambient_player.volume_db = -28.0
	_ambient_player.play()
	_airport_active = true

func _stop_airport_drone() -> void:
	_airport_active = false
	_ambient_player.stop()

func update_airport_drone(player_z: float) -> void:
	if not _airport_active:
		return
	var dist := maxf(StreetConstants.AIRPORT_Z - player_z, 0.0)
	var t := 1.0 - clampf(dist / 70.0, 0.0, 1.0)
	_ambient_player.volume_db = lerpf(-28.0, -10.0, t)

func notify_chase_started() -> void:
	_chase_count += 1
	_update_chase_layer()

func notify_chase_ended() -> void:
	_chase_count = maxi(_chase_count - 1, 0)
	_update_chase_layer()

func _update_chase_layer() -> void:
	if _chase_count > 0:
		if not _chase_player.playing:
			var stream: AudioStream = _streams.get("chase")
			if stream == null:
				return
			_chase_player.stream = _loopable_stream(stream, true)
			_chase_player.play()
	else:
		_chase_player.stop()

func play_win_sting() -> void:
	stop_level_audio()
	play_sfx("win_sting", 1.0, -2.0)

func play_death_sting() -> void:
	stop_level_audio()
	play_sfx("death_sting", 1.0, -2.0)


static func _loopable_stream(stream: AudioStream, loop: bool) -> AudioStream:
	if stream == null:
		return null
	if not stream is AudioStreamWAV:
		return stream
	var wav := (stream as AudioStreamWAV).duplicate() as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
	return wav
