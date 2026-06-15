class_name RunSave
extends Object

const SAVE_PATH := "user://best_run.save"

static func load_best() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if parsed is Dictionary:
		return parsed
	return {}


static func save_best(time_remaining: float, survivors_rescued: int) -> bool:
	var current := load_best()
	var best_time: float = float(current.get("time_remaining", -1.0))
	var best_survivors: int = int(current.get("survivors_rescued", -1))
	var is_new_best := (
		time_remaining > best_time
		or survivors_rescued > best_survivors
		or current.is_empty()
	)
	if not is_new_best:
		return false

	var data := {
		"time_remaining": time_remaining,
		"survivors_rescued": survivors_rescued,
		"saved_at_unix": Time.get_unix_time_from_system(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return true
