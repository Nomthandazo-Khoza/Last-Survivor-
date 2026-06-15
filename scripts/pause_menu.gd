extends CanvasLayer

var _is_open := false

func _ready() -> void:
	layer = 90
	visible = false
	_build_ui()

func _build_ui() -> void:
	var overlay := ColorRect.new()
	overlay.name = "Overlay"
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.color = Color(0.02, 0.04, 0.08, 0.82)
	add_child(overlay)

	var title := Label.new()
	title.text = "PAUSED"
	title.add_theme_font_size_override("font_size", 42)
	title.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
	title.set_anchors_preset(Control.PRESET_CENTER)
	title.position = Vector2(-180, -150)
	title.size = Vector2(360, 50)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(title)

	var resume_btn := _make_button("RESUME", Vector2(-120, -50))
	resume_btn.pressed.connect(_on_resume)
	add_child(resume_btn)

	var settings_btn := _make_button("SETTINGS", Vector2(-120, 10))
	settings_btn.pressed.connect(_on_settings)
	add_child(settings_btn)

	var menu_btn := _make_button("MAIN MENU", Vector2(-120, 70))
	menu_btn.pressed.connect(_on_main_menu)
	add_child(menu_btn)

	var quit_btn := _make_button("QUIT", Vector2(-120, 130))
	quit_btn.pressed.connect(_on_quit)
	add_child(quit_btn)

	var hint := Label.new()
	hint.text = "ESC — Resume"
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.45, 0.55, 0.65))
	hint.set_anchors_preset(Control.PRESET_CENTER)
	hint.position = Vector2(-180, 160)
	hint.size = Vector2(360, 24)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(hint)

func _make_button(text: String, btn_offset: Vector2) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.add_theme_font_size_override("font_size", 20)
	btn.set_anchors_preset(Control.PRESET_CENTER)
	btn.position = btn_offset
	btn.size = Vector2(240, 52)
	return btn

func toggle() -> void:
	if not GameManager.game_active or GameManager.boarding_in_progress:
		return
	_is_open = not _is_open
	visible = _is_open
	GameManager.game_paused = _is_open
	if _is_open:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_resume() -> void:
	AudioManager.play_ui_click()
	if _is_open:
		toggle()

func _on_settings() -> void:
	AudioManager.play_ui_click()
	var settings := CanvasLayer.new()
	settings.set_script(load("res://scripts/settings_menu.gd"))
	add_child(settings)

func _on_main_menu() -> void:
	AudioManager.play_ui_click()
	GameManager.game_paused = false
	GameManager.reset_game_state()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_quit() -> void:
	AudioManager.play_ui_click()
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if not _is_open:
		return
	if event.is_action_pressed("ui_cancel"):
		toggle()
		get_viewport().set_input_as_handled()
