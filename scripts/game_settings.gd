class_name GameSettings
extends Object

const SAVE_PATH := "user://settings.save"

static var master_volume := 1.0
static var sfx_volume := 1.0
static var music_volume := 1.0
static var mouse_sensitivity := 1.0

static func load_settings() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		apply_audio()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		apply_audio()
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		apply_audio()
		return
	var data: Dictionary = parsed
	master_volume = clampf(float(data.get("master_volume", 1.0)), 0.0, 1.0)
	sfx_volume = clampf(float(data.get("sfx_volume", 1.0)), 0.0, 1.0)
	music_volume = clampf(float(data.get("music_volume", 1.0)), 0.0, 1.0)
	mouse_sensitivity = clampf(float(data.get("mouse_sensitivity", 1.0)), 0.25, 2.0)
	apply_audio()

static func save_settings() -> void:
	var data := {
		"master_volume": master_volume,
		"sfx_volume": sfx_volume,
		"music_volume": music_volume,
		"mouse_sensitivity": mouse_sensitivity,
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(data))
	file.close()
	apply_audio()

static func apply_audio() -> void:
	if not AudioServer.bus_count > 0:
		return
	AudioServer.set_bus_volume_db(0, linear_to_db(master_volume))
	var music_idx := AudioServer.get_bus_index("Music")
	if music_idx >= 0:
		AudioServer.set_bus_volume_db(music_idx, linear_to_db(music_volume) - 8.0)
	var sfx_idx := AudioServer.get_bus_index("SFX")
	if sfx_idx >= 0:
		AudioServer.set_bus_volume_db(sfx_idx, linear_to_db(sfx_volume) - 4.0)
	var ambient_idx := AudioServer.get_bus_index("Ambient")
	if ambient_idx >= 0:
		AudioServer.set_bus_volume_db(ambient_idx, linear_to_db(sfx_volume) - 10.0)
