extends CanvasLayer

func _ready():
	layer = 100
	_build_screen()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _build_screen():
	var copy := _get_death_copy()

	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.05, 0.0, 0.0, 0.95)
	add_child(bg)

	var title = Label.new()
	title.text = copy.title
	title.add_theme_font_size_override("font_size", 56)
	title.add_theme_color_override("font_color", Color(1, 0.1, 0.1))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-280, -200)
	title.size = Vector2(560, 70)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var subtitle = Label.new()
	subtitle.text = copy.subtitle
	subtitle.add_theme_font_size_override("font_size", 20)
	subtitle.add_theme_color_override("font_color", Color(0.8, 0.4, 0.4))
	subtitle.set_anchors_preset(Control.PRESET_CENTER)
	subtitle.position = Vector2(-280, -110)
	subtitle.size = Vector2(560, 100)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(subtitle)

	var stats = Label.new()
	stats.text = _build_run_stats()
	stats.add_theme_font_size_override("font_size", 15)
	stats.add_theme_color_override("font_color", Color(0.55, 0.55, 0.6))
	stats.set_anchors_preset(Control.PRESET_CENTER)
	stats.position = Vector2(-280, 0)
	stats.size = Vector2(560, 60)
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(stats)

	var tip = Label.new()
	tip.text = copy.tip
	tip.add_theme_font_size_override("font_size", 15)
	tip.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))
	tip.set_anchors_preset(Control.PRESET_CENTER)
	tip.position = Vector2(-280, 70)
	tip.size = Vector2(560, 40)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(tip)

	var btn = Button.new()
	btn.text = "TRY AGAIN"
	btn.add_theme_font_size_override("font_size", 20)
	btn.set_anchors_preset(Control.PRESET_CENTER)
	btn.position = Vector2(-120, 130)
	btn.size = Vector2(240, 52)
	btn.pressed.connect(_on_try_again)
	add_child(btn)

	var quit_btn = Button.new()
	quit_btn.text = "QUIT"
	quit_btn.add_theme_font_size_override("font_size", 20)
	quit_btn.set_anchors_preset(Control.PRESET_CENTER)
	quit_btn.position = Vector2(-120, 200)
	quit_btn.size = Vector2(240, 52)
	quit_btn.pressed.connect(_on_quit)
	add_child(quit_btn)

func _get_death_copy() -> Dictionary:
	match GameManager.death_cause:
		GameManager.DeathCause.TIMER:
			return {
				"title": "TIME'S UP",
				"subtitle": (
					"The last plane left without you.\n"
					+ "Harven Airport fell silent behind the fog."
				),
				"tip": "Tip: Loot the supply cache (+5 min) and drive to the runway faster.",
			}
		GameManager.DeathCause.CAR:
			return {
				"title": "VEHICLE LOST",
				"subtitle": (
					"The sedan was overrun. Without wheels,\n"
					+ "the runway was too far to reach on foot."
				),
				"tip": "Tip: Avoid zombie swarms while driving — or ditch the car and run.",
			}
		GameManager.DeathCause.COMBAT:
			return {
				"title": "MARCUS FELL",
				"subtitle": (
					"The horde closed in before the gate.\n"
					+ "Another name lost to the streets of Harven."
				),
				"tip": "Tip: Use the SHOOT button and keep the crosshair on targets.",
			}
		_:
			return {
				"title": "YOU DIED",
				"subtitle": "The streets of Harven claimed another soul.",
				"tip": "Tip: Follow the signs north to Harven Airport.",
			}

func _build_run_stats() -> String:
	var time_left := int(maxf(GameManager.oxygen_time, 0.0))
	var living := maxi(GameManager.survivors_rescued - GameManager.survivors_lost, 0)
	return (
		"Time left: %02d:%02d  |  Survivors saved: %d  |  Lost: %d"
		% [int(time_left / 60.0), time_left % 60, living, GameManager.survivors_lost]
	)

func _on_try_again():
	AudioManager.play_ui_click()
	GameManager.show_intro = false
	GameManager.start_game()
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_quit():
	AudioManager.play_ui_click()
	get_tree().quit()
