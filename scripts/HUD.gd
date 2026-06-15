extends CanvasLayer

const VirtualStick := preload("res://scripts/ui/virtual_stick.gd")
const TouchAimPad := preload("res://scripts/ui/touch_aim_pad.gd")

var countdown_label: Label
var countdown_subtitle_label: Label
var objective_label: Label
var survivor_label: Label
var prompt_label: Label
var health_label: Label
var movement_debug_label: Label
var flash: ColorRect
var gun_panel: Control
var gun_barrel: ColorRect
var shoot_button: Button
var interact_button: Button
var jump_button: Button
var gun_hint_label: Label
var touch_controls: Control
var move_stick: Control
var look_stick: Control
var aim_zone: Control
var compass_panel: Control
var compass_arrow: Label
var compass_label: Label
var story_panel: PanelContainer
var story_speaker_label: Label
var story_text_label: Label
var _story_hide_tween: Tween
var progress_label: Label

func _ready():
	layer = 20
	add_to_group("hud")
	_build_hud()
	GameManager.player_damaged.connect(_on_player_damaged)
	GameManager.health_changed.connect(_on_health_changed)
	GameManager.refresh_objective()
	update_countdown(GameManager.countdown_time)
	update_survivors(GameManager.survivors_rescued)
	update_mission_checklist()

func _build_hud():
	flash = ColorRect.new()
	flash.name = "Flash"
	flash.color = Color(1, 0, 0, 0.5)
	flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.visible = false
	add_child(flash)

	objective_label = Label.new()
	objective_label.name = "ObjectiveLabel"
	objective_label.position = Vector2(20, 20)
	objective_label.size = Vector2(700, 30)
	objective_label.add_theme_color_override("font_color", Color(0, 1, 0.75))
	objective_label.add_theme_font_size_override("font_size", 16)
	add_child(objective_label)

	health_label = Label.new()
	health_label.name = "HealthLabel"
	health_label.position = Vector2(20, 48)
	health_label.size = Vector2(300, 26)
	health_label.add_theme_color_override("font_color", Color(1, 0.5, 0.5))
	health_label.add_theme_font_size_override("font_size", 14)
	add_child(health_label)

	progress_label = Label.new()
	progress_label.name = "ProgressLabel"
	progress_label.position = Vector2(20, 72)
	progress_label.size = Vector2(760, 22)
	progress_label.add_theme_font_size_override("font_size", 11)
	progress_label.add_theme_color_override("font_color", Color(0.55, 0.8, 0.95))
	add_child(progress_label)

	survivor_label = Label.new()
	survivor_label.name = "SurvivorLabel"
	survivor_label.text = "SURVIVORS: 0"
	survivor_label.modulate = Color(0.2, 1.0, 0.4)
	survivor_label.position = Vector2(10, 96)
	survivor_label.size = Vector2(300, 26)
	survivor_label.add_theme_font_size_override("font_size", 14)
	add_child(survivor_label)

	countdown_label = Label.new()
	countdown_label.name = "CountdownLabel"
	countdown_label.text = "45:00"
	countdown_label.anchor_left = 0.5
	countdown_label.anchor_right = 0.5
	countdown_label.anchor_top = 0.0
	countdown_label.anchor_bottom = 0.0
	countdown_label.offset_left = -80
	countdown_label.offset_right = 80
	countdown_label.offset_top = 10
	countdown_label.offset_bottom = 50
	countdown_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_label.add_theme_font_size_override("font_size", 28)
	countdown_label.add_theme_color_override("font_color", Color(1, 1, 1))
	add_child(countdown_label)

	countdown_subtitle_label = Label.new()
	countdown_subtitle_label.name = "CountdownSubtitleLabel"
	countdown_subtitle_label.text = "UNTIL LAST PLANE"
	countdown_subtitle_label.anchor_left = 0.5
	countdown_subtitle_label.anchor_right = 0.5
	countdown_subtitle_label.anchor_top = 0.0
	countdown_subtitle_label.anchor_bottom = 0.0
	countdown_subtitle_label.offset_left = -80
	countdown_subtitle_label.offset_right = 80
	countdown_subtitle_label.offset_top = 44
	countdown_subtitle_label.offset_bottom = 66
	countdown_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	countdown_subtitle_label.add_theme_font_size_override("font_size", 11)
	countdown_subtitle_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	add_child(countdown_subtitle_label)

	var crosshair = Label.new()
	crosshair.name = "Crosshair"
	crosshair.text = "+"
	crosshair.add_theme_font_size_override("font_size", 28)
	crosshair.add_theme_color_override("font_color", Color(1, 1, 1, 0.8))
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-8, -14)
	add_child(crosshair)

	prompt_label = Label.new()
	prompt_label.name = "PromptLabel"
	prompt_label.text = "Press E to interact"
	prompt_label.add_theme_font_size_override("font_size", 16)
	prompt_label.add_theme_color_override("font_color", Color(1, 1, 0.6, 0.9))
	prompt_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	prompt_label.position = Vector2(0, -60)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.visible = false
	add_child(prompt_label)

	movement_debug_label = Label.new()
	movement_debug_label.name = "MovementDebugLabel"
	movement_debug_label.position = Vector2(20, 118)
	movement_debug_label.size = Vector2(520, 80)
	movement_debug_label.add_theme_font_size_override("font_size", 12)
	movement_debug_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.2))
	movement_debug_label.visible = false
	add_child(movement_debug_label)

	_build_story_panel()
	_build_touch_controls()
	_build_compass()

func _build_story_panel() -> void:
	story_panel = PanelContainer.new()
	story_panel.name = "StoryPanel"
	story_panel.visible = false
	story_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	story_panel.offset_left = 80.0
	story_panel.offset_right = -80.0
	story_panel.offset_top = -150.0
	story_panel.offset_bottom = -78.0
	add_child(story_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_top", 10)
	margin.add_theme_constant_override("margin_bottom", 10)
	story_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	margin.add_child(vbox)

	story_speaker_label = Label.new()
	story_speaker_label.name = "StorySpeaker"
	story_speaker_label.add_theme_font_size_override("font_size", 11)
	story_speaker_label.add_theme_color_override("font_color", Color(0.45, 0.85, 1.0))
	vbox.add_child(story_speaker_label)

	story_text_label = Label.new()
	story_text_label.name = "StoryText"
	story_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	story_text_label.add_theme_font_size_override("font_size", 15)
	story_text_label.add_theme_color_override("font_color", Color(0.95, 0.95, 0.9))
	vbox.add_child(story_text_label)

func show_story_beat(speaker: String, text: String, duration: float = 5.0) -> void:
	if story_panel == null:
		return
	if _story_hide_tween and _story_hide_tween.is_valid():
		_story_hide_tween.kill()

	story_speaker_label.text = speaker.to_upper()
	story_text_label.text = text
	story_panel.visible = true
	story_panel.modulate.a = 1.0

	_story_hide_tween = create_tween()
	_story_hide_tween.tween_interval(duration)
	_story_hide_tween.tween_property(story_panel, "modulate:a", 0.0, 0.45)
	_story_hide_tween.tween_callback(func() -> void:
		if story_panel:
			story_panel.visible = false
	)

func _build_compass() -> void:
	compass_panel = Control.new()
	compass_panel.name = "CompassPanel"
	compass_panel.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	compass_panel.offset_left = -118.0
	compass_panel.offset_top = 72.0
	compass_panel.offset_right = -14.0
	compass_panel.offset_bottom = 132.0
	add_child(compass_panel)

	var compass_bg := ColorRect.new()
	compass_bg.color = Color(0.04, 0.06, 0.1, 0.72)
	compass_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	compass_panel.add_child(compass_bg)

	compass_label = Label.new()
	compass_label.name = "CompassLabel"
	compass_label.text = "AIRPORT"
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	compass_label.offset_top = 2.0
	compass_label.offset_bottom = 22.0
	compass_label.add_theme_font_size_override("font_size", 11)
	compass_label.add_theme_color_override("font_color", Color(0.55, 0.9, 1.0))
	compass_panel.add_child(compass_label)

	compass_arrow = Label.new()
	compass_arrow.name = "CompassArrow"
	compass_arrow.text = "▲"
	compass_arrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	compass_arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	compass_arrow.set_anchors_preset(Control.PRESET_CENTER)
	compass_arrow.offset_left = -14.0
	compass_arrow.offset_right = 14.0
	compass_arrow.offset_top = -6.0
	compass_arrow.offset_bottom = 22.0
	compass_arrow.pivot_offset = Vector2(14, 14)
	compass_arrow.add_theme_font_size_override("font_size", 24)
	compass_arrow.add_theme_color_override("font_color", Color(0.25, 0.95, 1.0))
	compass_panel.add_child(compass_arrow)

func _build_touch_controls() -> void:
	touch_controls = Control.new()
	touch_controls.name = "TouchControls"
	touch_controls.set_anchors_preset(Control.PRESET_FULL_RECT)
	touch_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(touch_controls)

	aim_zone = TouchAimPad.new()
	aim_zone.name = "AimZone"
	aim_zone.hint_text = "DRAG HERE TO AIM"
	aim_zone.anchor_left = 0.42
	aim_zone.anchor_top = 0.06
	aim_zone.anchor_right = 1.0
	aim_zone.anchor_bottom = 1.0
	aim_zone.offset_left = 0.0
	aim_zone.offset_top = 0.0
	aim_zone.offset_right = 0.0
	aim_zone.offset_bottom = -96.0
	aim_zone.aim_drag.connect(_on_aim_pad_drag)
	touch_controls.add_child(aim_zone)

	move_stick = VirtualStick.new()
	move_stick.name = "MoveStick"
	move_stick.hint_text = "MOVE"
	move_stick.pad_radius = 78.0
	move_stick.knob_radius = 30.0
	move_stick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	move_stick.offset_left = 12.0
	move_stick.offset_top = -210.0
	move_stick.offset_right = 192.0
	move_stick.offset_bottom = -18.0
	move_stick.stick_changed.connect(_on_move_stick_changed)
	move_stick.stick_released.connect(_on_move_stick_released)
	touch_controls.add_child(move_stick)

	look_stick = VirtualStick.new()
	look_stick.name = "LookStick"
	look_stick.hint_text = "AIM"
	look_stick.pad_radius = 78.0
	look_stick.knob_radius = 30.0
	look_stick.deadzone = 0.22
	look_stick.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	look_stick.offset_left = -210.0
	look_stick.offset_top = -280.0
	look_stick.offset_right = -10.0
	look_stick.offset_bottom = -88.0
	look_stick.stick_changed.connect(_on_look_stick_changed)
	look_stick.stick_released.connect(_on_look_stick_released)
	touch_controls.add_child(look_stick)

	gun_panel = Control.new()
	gun_panel.name = "GunHUD"
	gun_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	gun_panel.offset_left = -250.0
	gun_panel.offset_top = -82.0
	gun_panel.offset_right = -18.0
	gun_panel.offset_bottom = -78.0
	touch_controls.add_child(gun_panel)

	var gun_mat := Color(0.22, 0.22, 0.26)
	var barrel_mat := Color(0.14, 0.14, 0.18)
	var grip_mat := Color(0.38, 0.24, 0.12)

	gun_barrel = ColorRect.new()
	gun_barrel.name = "GunBarrel"
	gun_barrel.color = barrel_mat
	gun_barrel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_barrel.position = Vector2(8, 18)
	gun_barrel.size = Vector2(72, 10)
	gun_panel.add_child(gun_barrel)

	var gun_body := ColorRect.new()
	gun_body.color = gun_mat
	gun_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_body.position = Vector2(34, 14)
	gun_body.size = Vector2(78, 18)
	gun_panel.add_child(gun_body)

	var gun_grip := ColorRect.new()
	gun_grip.color = grip_mat
	gun_grip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_grip.position = Vector2(88, 24)
	gun_grip.size = Vector2(16, 28)
	gun_panel.add_child(gun_grip)

	var gun_title := Label.new()
	gun_title.text = "RIFLE"
	gun_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	gun_title.position = Vector2(8, 0)
	gun_title.add_theme_font_size_override("font_size", 11)
	gun_title.add_theme_color_override("font_color", Color(0.75, 0.85, 1.0))
	gun_panel.add_child(gun_title)

	gun_hint_label = Label.new()
	gun_hint_label.name = "GunHint"
	gun_hint_label.text = "AIM + FIRE  |  JUMP short obstacles  |  Space = jump"
	gun_hint_label.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	gun_hint_label.offset_left = -420.0
	gun_hint_label.offset_top = -108.0
	gun_hint_label.offset_right = -18.0
	gun_hint_label.offset_bottom = -82.0
	gun_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	gun_hint_label.add_theme_font_size_override("font_size", 10)
	gun_hint_label.add_theme_color_override("font_color", Color(0.65, 0.72, 0.8))
	gun_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_controls.add_child(gun_hint_label)

	interact_button = Button.new()
	interact_button.name = "InteractButton"
	interact_button.text = "USE"
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	interact_button.offset_left = 200.0
	interact_button.offset_top = -78.0
	interact_button.offset_right = 310.0
	interact_button.offset_bottom = -14.0
	interact_button.custom_minimum_size = Vector2(104, 58)
	interact_button.add_theme_font_size_override("font_size", 18)
	interact_button.focus_mode = Control.FOCUS_NONE
	interact_button.pressed.connect(_on_interact_pressed)
	touch_controls.add_child(interact_button)

	jump_button = Button.new()
	jump_button.name = "JumpButton"
	jump_button.text = "JUMP"
	jump_button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	jump_button.offset_left = 318.0
	jump_button.offset_top = -78.0
	jump_button.offset_right = 418.0
	jump_button.offset_bottom = -14.0
	jump_button.custom_minimum_size = Vector2(96, 58)
	jump_button.add_theme_font_size_override("font_size", 18)
	jump_button.focus_mode = Control.FOCUS_NONE
	jump_button.pressed.connect(_on_jump_pressed)
	touch_controls.add_child(jump_button)

	shoot_button = Button.new()
	shoot_button.name = "ShootButton"
	shoot_button.text = "FIRE"
	shoot_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	shoot_button.offset_left = -280.0
	shoot_button.offset_top = -82.0
	shoot_button.offset_right = -12.0
	shoot_button.offset_bottom = -10.0
	shoot_button.custom_minimum_size = Vector2(260, 68)
	shoot_button.add_theme_font_size_override("font_size", 28)
	shoot_button.focus_mode = Control.FOCUS_NONE
	shoot_button.mouse_filter = Control.MOUSE_FILTER_STOP
	shoot_button.pressed.connect(_on_shoot_pressed)
	touch_controls.add_child(shoot_button)


func _get_player() -> Node:
	return get_tree().get_first_node_in_group("player")


func _on_move_stick_changed(direction: Vector2) -> void:
	var player := _get_player()
	if player and player.has_method("set_touch_move"):
		player.set_touch_move(direction)


func _on_move_stick_released() -> void:
	_on_move_stick_changed(Vector2.ZERO)


func _on_aim_pad_drag(relative: Vector2) -> void:
	var player := _get_player()
	if player and player.has_method("apply_touch_aim_drag"):
		player.apply_touch_aim_drag(relative)


func _on_look_stick_changed(direction: Vector2) -> void:
	var player := _get_player()
	if player and player.has_method("set_touch_look"):
		player.set_touch_look(direction)


func _on_look_stick_released() -> void:
	_on_look_stick_changed(Vector2.ZERO)


func is_pointer_on_controls(screen_pos: Vector2) -> bool:
	if touch_controls == null:
		return false
	for node_name in ["MoveStick", "LookStick", "ShootButton", "InteractButton", "JumpButton", "AimZone"]:
		var ctrl := touch_controls.get_node_or_null(node_name) as Control
		if ctrl and ctrl.visible and ctrl.get_global_rect().has_point(screen_pos):
			return true
	return false


func _input(event: InputEvent) -> void:
	if not GameManager.is_playing():
		return

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F:
			_fire_player_weapon()
			get_viewport().set_input_as_handled()

func _on_shoot_pressed() -> void:
	_fire_player_weapon()


func _on_interact_pressed() -> void:
	if not GameManager.is_playing():
		return
	var player := _get_player()
	if player and player.has_method("try_interact"):
		player.try_interact()


func _on_jump_pressed() -> void:
	if not GameManager.is_playing():
		return
	var player := _get_player()
	if player and player.has_method("try_jump"):
		player.try_jump()


func _fire_player_weapon() -> void:
	if not GameManager.is_playing():
		return
	var player := _get_player()
	if player and player.has_method("shoot_weapon"):
		player.shoot_weapon()

func play_gun_recoil() -> void:
	if gun_panel == null:
		return
	var start_pos := gun_panel.position
	var tween := create_tween()
	tween.tween_property(gun_panel, "position", start_pos + Vector2(-14, 5), 0.05)
	tween.tween_property(gun_panel, "position", start_pos, 0.12)

func set_gun_cooldown(ready: bool) -> void:
	if shoot_button:
		shoot_button.disabled = not ready
		shoot_button.text = "FIRE" if ready else "..."
		shoot_button.modulate = Color(1, 1, 1, 1) if ready else Color(0.75, 0.75, 0.75, 0.9)

func _process(_delta):
	health_label.text = "HEALTH: %d" % int(GameManager.player_health)
	if GameManager.game_paused:
		return
	_update_compass()

func _update_compass() -> void:
	if compass_arrow == null or compass_label == null:
		return
	if not GameManager.game_active:
		compass_panel.visible = false
		return
	compass_panel.visible = true

	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return

	var dist_m := int(maxf(StreetConstants.AIRPORT_Z - player.global_position.z, 0.0))
	compass_label.text = "AIRPORT %dm" % dist_m

	var cam: Camera3D = player.get_node_or_null("CameraRoot/SpringArm/PlayerCamera") as Camera3D
	if cam == null:
		return

	var forward := -cam.global_transform.basis.z
	forward.y = 0.0
	if forward.length() < 0.001:
		return
	forward = forward.normalized()

	var north := Vector3(0.0, 0.0, 1.0)
	var north_dot_right := north.dot(cam.global_transform.basis.x)
	var north_dot_forward := north.dot(forward)
	compass_arrow.rotation = atan2(north_dot_right, north_dot_forward)

func set_objective(text: String):
	objective_label.text = text

func update_mission_checklist() -> void:
	if progress_label:
		progress_label.text = GameManager.get_mission_checklist()

func update_survivors(count: int) -> void:
	if survivor_label:
		var text := "SURVIVORS: %d/%d" % [count, GameManager.SURVIVORS_MAX]
		if GameManager.survivors_lost > 0:
			text += " (lost: %d)" % GameManager.survivors_lost
		survivor_label.text = text

func set_movement_debug_visible(visible: bool) -> void:
	if movement_debug_label:
		movement_debug_label.visible = visible
		if visible:
			movement_debug_label.text = "F3 debug ON — press W and read status below"

func update_movement_debug(model_yaw_deg: float, speed: float, facing_dot: float, status: String) -> void:
	if movement_debug_label == null or not movement_debug_label.visible:
		return
	movement_debug_label.text = (
		"DEBUG (F3)\n"
		+ "Speed: %.1f  Model Y: %.0f°  Face·Vel: %.2f  [%s]"
		% [speed, model_yaw_deg, facing_dot, status]
	)

func show_prompt(text: String):
	prompt_label.text = text
	prompt_label.visible = true

func hide_prompt():
	prompt_label.visible = false


func set_driving_mode(active: bool) -> void:
	if shoot_button:
		shoot_button.visible = not active
	if gun_panel:
		gun_panel.visible = not active
	if jump_button:
		jump_button.visible = not active
	if gun_hint_label:
		if active:
			gun_hint_label.text = "MOVE stick = drive  |  AIM stick = camera  |  E = exit car"
		else:
			gun_hint_label.text = "AIM + FIRE  |  JUMP short obstacles  |  Space = jump"

func fade_to_black(duration: float = 1.0) -> void:
	flash.color = Color(0, 0, 0, 1)
	flash.modulate = Color(1, 1, 1, 0)
	flash.visible = true
	var tween := create_tween()
	tween.tween_property(flash, "modulate:a", 1.0, duration)
	await tween.finished

func clear_screen_fade() -> void:
	if flash == null:
		return
	flash.visible = false
	flash.modulate = Color(1, 1, 1, 0)

func flash_screen(color: Color):
	flash.modulate = color
	flash.visible = true
	var tween = create_tween()
	tween.tween_property(flash, "modulate:a", 0.0, 0.4)
	tween.tween_callback(func(): flash.visible = false)

func _on_health_changed(current_health: float) -> void:
	health_label.text = "HEALTH: %d" % int(current_health)

func update_health(current_health: float) -> void:
	health_label.text = "HEALTH: %d" % int(current_health)

func _on_player_damaged(_amount: float) -> void:
	flash_screen(Color(1, 0, 0, 0.3))

func update_countdown(seconds: float):
	var clamped_seconds := maxf(seconds, 0.0)
	var total_secs := int(clamped_seconds)
	var m := int(total_secs / 60.0)
	var s := total_secs % 60
	countdown_label.text = "%02d:%02d" % [m, s]
	if clamped_seconds < 300:
		countdown_label.modulate = Color(1, 0.2, 0.2)
	elif clamped_seconds < 600:
		countdown_label.modulate = Color(1, 0.6, 0.1)
	else:
		countdown_label.modulate = Color(1, 1, 1)
