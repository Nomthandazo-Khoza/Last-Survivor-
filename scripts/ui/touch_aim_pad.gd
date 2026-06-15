extends Control

## Drag anywhere on this pad to aim (like a trackpad).

signal aim_drag(delta: Vector2)

@export var hint_text: String = "DRAG TO AIM"

var _dragging := false
var _pointer_id := -1
var _last_pos := Vector2.ZERO
var _hint: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_visuals()


func _build_visuals() -> void:
	var bg := ColorRect.new()
	bg.name = "Bg"
	bg.color = Color(0.06, 0.08, 0.12, 0.22)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var border := _BorderDraw.new()
	border.name = "Border"
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(border)

	var cross := Label.new()
	cross.name = "Cross"
	cross.text = "+"
	cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cross.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cross.set_anchors_preset(Control.PRESET_CENTER)
	cross.offset_left = -12.0
	cross.offset_right = 12.0
	cross.offset_top = -16.0
	cross.offset_bottom = 16.0
	cross.add_theme_font_size_override("font_size", 26)
	cross.add_theme_color_override("font_color", Color(1, 1, 1, 0.35))
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cross)

	_hint = Label.new()
	_hint.name = "Hint"
	_hint.text = hint_text
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_hint.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_bottom = -6.0
	_hint.offset_top = -24.0
	_hint.add_theme_font_size_override("font_size", 10)
	_hint.add_theme_color_override("font_color", Color(0.7, 0.82, 0.95, 0.8))
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_press(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		if event.index == _pointer_id:
			_emit_drag(event.relative)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_press(0, event.position, event.pressed)
	elif event is InputEventMouseMotion and _dragging and _pointer_id == 0:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_emit_drag(event.relative)


func _handle_press(pointer_id: int, local_pos: Vector2, pressed: bool) -> void:
	if pressed:
		if _dragging:
			return
		_dragging = true
		_pointer_id = pointer_id
		_last_pos = local_pos
		if _hint:
			_hint.visible = false
		accept_event()
	else:
		if pointer_id != _pointer_id:
			return
		_dragging = false
		_pointer_id = -1
		if _hint:
			_hint.visible = true
		accept_event()


func _emit_drag(relative: Vector2) -> void:
	if relative.length_squared() > 0.0:
		aim_drag.emit(relative)


class _BorderDraw extends Control:
	func _draw() -> void:
		var rect := Rect2(Vector2(4, 4), size - Vector2(8, 8))
		draw_rect(rect, Color(0.3, 0.55, 0.8, 0.45), false, 2.0)
