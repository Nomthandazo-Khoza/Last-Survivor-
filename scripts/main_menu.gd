extends CanvasLayer

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build_menu()
	AudioManager.start_menu_audio()

func _build_menu():
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.01, 0.01, 0.04)
	add_child(bg)

	var scanline = ColorRect.new()
	scanline.set_anchors_preset(Control.PRESET_FULL_RECT)
	scanline.color = Color(0.0, 0.3, 0.6, 0.03)
	add_child(scanline)

	var title = Label.new()
	title.text = "LAST SURVIVOR"
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(0.0, 1.0, 0.75))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-350, -240)
	title.size = Vector2(700, 80)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var tagline = Label.new()
	tagline.text = "Rescue survivors. Reach Harven Airport. Board the last plane."
	tagline.add_theme_font_size_override("font_size", 18)
	tagline.add_theme_color_override("font_color", Color(0.5, 0.7, 1.0))
	tagline.set_anchors_preset(Control.PRESET_CENTER)
	tagline.position = Vector2(-350, -150)
	tagline.size = Vector2(700, 30)
	tagline.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(tagline)

	var line = ColorRect.new()
	line.set_anchors_preset(Control.PRESET_CENTER)
	line.position = Vector2(-200, -100)
	line.size = Vector2(400, 2)
	line.color = Color(0.0, 1.0, 0.75, 0.4)
	add_child(line)

	var best_label := Label.new()
	best_label.text = _format_best_run()
	best_label.add_theme_font_size_override("font_size", 14)
	best_label.add_theme_color_override("font_color", Color(0.45, 0.85, 0.65))
	best_label.set_anchors_preset(Control.PRESET_CENTER)
	best_label.position = Vector2(-280, -82)
	best_label.size = Vector2(560, 24)
	best_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(best_label)

	var play_btn = _make_button("PLAY GAME", Vector2(-120, -60))
	play_btn.pressed.connect(_on_play)
	add_child(play_btn)

	var how_btn = _make_button("HOW TO PLAY", Vector2(-120, 10))
	how_btn.pressed.connect(_on_how_to_play)
	add_child(how_btn)

	var settings_btn = _make_button("SETTINGS", Vector2(-120, 80))
	settings_btn.pressed.connect(_on_settings)
	add_child(settings_btn)

	var quit_btn = _make_button("QUIT", Vector2(-120, 150))
	quit_btn.pressed.connect(_on_quit)
	add_child(quit_btn)

	GameSettings.load_settings()

	var version = Label.new()
	version.text = "v0.2 — Harven City Run"
	version.add_theme_font_size_override("font_size", 12)
	version.add_theme_color_override("font_color", Color(0.3, 0.3, 0.4))
	version.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	version.position = Vector2(16, -30)
	add_child(version)

	var hint = Label.new()
	hint.text = "WASD — Move    Mouse — Look    SHOOT — Fire    E — Interact    ESC — Pause"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.3, 0.4, 0.5))
	hint.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.position = Vector2(-560, -30)
	hint.size = Vector2(550, 20)
	add_child(hint)

func _format_best_run() -> String:
	var best := RunSave.load_best()
	if best.is_empty():
		return "Best run: none yet — board the plane to set a record"
	var time_left := int(float(best.get("time_remaining", 0.0)))
	var survivors := int(best.get("survivors_rescued", 0))
	return "Best run: %02d:%02d remaining — %d survivors rescued" % [
		int(time_left / 60.0), time_left % 60, survivors
	]

func _make_button(text: String, btn_offset: Vector2) -> Button:
	var btn = Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", 22)
	btn.set_anchors_preset(Control.PRESET_CENTER)
	btn.position = btn_offset
	btn.size = Vector2(240, 56)
	return btn

func _on_play() -> void:
	AudioManager.play_ui_click()
	GameManager.show_intro = true
	get_tree().change_scene_to_file("res://scenes/Main.tscn")

func _on_how_to_play():
	AudioManager.play_ui_click()
	_show_instructions()

func _on_settings() -> void:
	AudioManager.play_ui_click()
	_open_settings()

func _open_settings() -> void:
	var settings_scene: PackedScene = load("res://scenes/SettingsMenu.tscn") as PackedScene
	if settings_scene == null:
		var settings_layer := CanvasLayer.new()
		settings_layer.set_script(load("res://scripts/settings_menu.gd"))
		add_child(settings_layer)
		return
	add_child(settings_scene.instantiate())

func _on_quit():
	AudioManager.play_ui_click()
	get_tree().quit()

func _show_instructions():
	var overlay = ColorRect.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.0, 0.0, 0.08, 0.96)
	add_child(overlay)

	var instructions = Label.new()
	instructions.text = """HOW TO PLAY

WASD ............. Move
Mouse ............ Look around
Left Click / F ... Shoot (aim with crosshair)
E ................ Interact with objects
ESC .............. Release mouse

OBJECTIVE:
  Rescue survivors · Find car keys · Loot supply cache ·
  Defeat the airport guard · Reach the plane

WARNING: The countdown is the last plane departure.
		 Follow the main road NORTH to the airport."""
	instructions.add_theme_font_size_override("font_size", 18)
	instructions.add_theme_color_override("font_color", Color(0.0, 1.0, 0.75))
	instructions.set_anchors_preset(Control.PRESET_CENTER)
	instructions.position = Vector2(-280, -220)
	instructions.size = Vector2(560, 440)
	add_child(instructions)

	var back_btn = Button.new()
	back_btn.text = "BACK"
	back_btn.add_theme_font_size_override("font_size", 20)
	back_btn.set_anchors_preset(Control.PRESET_CENTER)
	back_btn.position = Vector2(-80, 220)
	back_btn.size = Vector2(160, 48)
	back_btn.pressed.connect(func():
		overlay.queue_free()
		instructions.queue_free()
		back_btn.queue_free()
	)
	add_child(back_btn)
