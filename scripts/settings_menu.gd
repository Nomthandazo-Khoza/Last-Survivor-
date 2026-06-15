extends CanvasLayer

signal closed

var _overlay: ColorRect
var _panel: PanelContainer

func _ready() -> void:
	layer = 110
	_build_ui()
	GameSettings.load_settings()
	_sync_sliders()

func _build_ui() -> void:
	_overlay = ColorRect.new()
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.color = Color(0.0, 0.0, 0.05, 0.9)
	add_child(_overlay)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.position = Vector2(-260, -220)
	_panel.size = Vector2(520, 440)
	add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 16)
	margin.add_theme_constant_override("margin_bottom", 16)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := Label.new()
	title.text = "SETTINGS"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color(0.5, 0.95, 1.0))
	vbox.add_child(title)

	vbox.add_child(_make_slider_row("Master Volume", "MasterSlider", 0.0, 1.0, 1.0))
	vbox.add_child(_make_slider_row("Music Volume", "MusicSlider", 0.0, 1.0, 1.0))
	vbox.add_child(_make_slider_row("SFX Volume", "SfxSlider", 0.0, 1.0, 1.0))
	vbox.add_child(_make_slider_row("Mouse Sensitivity", "MouseSlider", 0.25, 2.0, 1.0))

	var back_btn := Button.new()
	back_btn.text = "BACK"
	back_btn.add_theme_font_size_override("font_size", 18)
	back_btn.pressed.connect(_on_back)
	vbox.add_child(back_btn)

func _make_slider_row(label_text: String, slider_name: String, min_v: float, max_v: float, default_v: float) -> VBoxContainer:
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)

	var label := Label.new()
	label.name = label_text.replace(" ", "") + "Label"
	label.text = label_text
	label.add_theme_font_size_override("font_size", 14)
	box.add_child(label)

	var slider := HSlider.new()
	slider.name = slider_name
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = 0.05
	slider.value = default_v
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.value_changed.connect(_on_slider_changed)
	box.add_child(slider)

	return box

func _sync_sliders() -> void:
	_set_slider("MasterSlider", GameSettings.master_volume)
	_set_slider("MusicSlider", GameSettings.music_volume)
	_set_slider("SfxSlider", GameSettings.sfx_volume)
	_set_slider("MouseSlider", GameSettings.mouse_sensitivity)
	_refresh_labels()

func _set_slider(slider_name: String, value: float) -> void:
	var slider := _find_slider(slider_name)
	if slider:
		slider.value = value

func _find_slider(slider_name: String) -> HSlider:
	return _panel.find_child(slider_name, true, false) as HSlider

func _on_slider_changed(_value: float) -> void:
	GameSettings.master_volume = _find_slider("MasterSlider").value
	GameSettings.music_volume = _find_slider("MusicSlider").value
	GameSettings.sfx_volume = _find_slider("SfxSlider").value
	GameSettings.mouse_sensitivity = _find_slider("MouseSlider").value
	GameSettings.save_settings()
	_refresh_labels()

func _refresh_labels() -> void:
	_set_label("MasterVolumeLabel", "Master Volume: %d%%" % int(GameSettings.master_volume * 100.0))
	_set_label("MusicVolumeLabel", "Music Volume: %d%%" % int(GameSettings.music_volume * 100.0))
	_set_label("SfxVolumeLabel", "SFX Volume: %d%%" % int(GameSettings.sfx_volume * 100.0))
	_set_label(
		"MouseSensitivityLabel",
		"Mouse Sensitivity: %.0f%%" % (GameSettings.mouse_sensitivity * 100.0)
	)

func _set_label(label_name: String, text: String) -> void:
	var label := _panel.find_child(label_name, true, false) as Label
	if label:
		label.text = text

func _on_back() -> void:
	AudioManager.play_ui_click()
	closed.emit()
	queue_free()
