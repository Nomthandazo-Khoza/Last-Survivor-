extends CanvasLayer

func _ready() -> void:
	layer = 30
	_build_win_screen()

func _build_win_screen():
	# Dark overlay
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.05, 0.92)
	add_child(bg)

	# MISSION COMPLETE title
	var title = Label.new()
	title.text = "MISSION COMPLETE"
	title.add_theme_font_size_override("font_size", 48)
	title.add_theme_color_override("font_color", Color(0, 1, 0.7))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-300, -160)
	title.size = Vector2(600, 60)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	# Subtitle
	var subtitle = Label.new()
	subtitle.text = _build_win_subtitle() + "\n\nThe engines roared. Harven City fell behind."
	subtitle.add_theme_font_size_override("font_size", 22)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.9, 1.0))
	subtitle.set_anchors_preset(Control.PRESET_CENTER)
	subtitle.position = Vector2(-300, -80)
	subtitle.size = Vector2(600, 80)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(subtitle)

	# Stats label
	var stats = Label.new()
	stats.name = "StatsLabel"
	var time_left := int(GameManager.time_remaining_at_win)
	var stats_lines: PackedStringArray = [
		"Time remaining: %02d:%02d" % [int(time_left / 60.0), time_left % 60],
		"Survivors rescued: %d" % GameManager.survivors_rescued,
		"Survivors lost: %d" % GameManager.survivors_lost,
	]
	if GameManager.last_run_was_best:
		stats_lines.append("NEW BEST RUN!")
	var best := RunSave.load_best()
	if not best.is_empty():
		var best_time := int(float(best.get("time_remaining", 0.0)))
		stats_lines.append(
			"Best: %02d:%02d — %d survivors"
			% [int(best_time / 60.0), best_time % 60, int(best.get("survivors_rescued", 0))]
		)
	stats.text = "\n".join(stats_lines)
	stats.add_theme_font_size_override("font_size", 18)
	stats.add_theme_color_override("font_color", Color(0.6, 1.0, 0.6))
	stats.set_anchors_preset(Control.PRESET_CENTER)
	stats.position = Vector2(-300, 20)
	stats.size = Vector2(600, 40)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(stats)

	# Play Again button
	var btn = Button.new()
	btn.text = "PLAY AGAIN"
	btn.add_theme_font_size_override("font_size", 20)
	btn.set_anchors_preset(Control.PRESET_CENTER)
	btn.position = Vector2(-120, 100)
	btn.size = Vector2(240, 52)
	btn.pressed.connect(_on_play_again)
	add_child(btn)

	# Quit button
	var quit_btn = Button.new()
	quit_btn.text = "QUIT"
	quit_btn.add_theme_font_size_override("font_size", 20)
	quit_btn.set_anchors_preset(Control.PRESET_CENTER)
	quit_btn.position = Vector2(-120, 170)
	quit_btn.size = Vector2(240, 52)
	quit_btn.pressed.connect(_on_quit)
	add_child(quit_btn)

func _build_win_subtitle() -> String:
	var rescued := GameManager.survivors_rescued
	if rescued >= GameManager.SURVIVORS_REQUIRED:
		return "Marcus and the survivors reached the airport. The last plane was waiting."
	if rescued == 1:
		return "Marcus escaped with one survivor. The plane was still waiting."
	return "Marcus reached the airport alone. The last plane was waiting."

func _on_play_again():
	AudioManager.play_ui_click()
	GameManager.start_game()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_quit():
	AudioManager.play_ui_click()
	get_tree().quit()
