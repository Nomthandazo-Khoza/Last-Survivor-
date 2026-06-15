extends Control

## On-screen joystick / touchpad. Emits normalized direction while dragged.

signal stick_changed(direction: Vector2)
signal stick_released

@export var pad_radius: float = 72.0
@export var knob_radius: float = 26.0
@export var deadzone: float = 0.12
@export var hint_text: String = "DRAG"

var _dragging := false
var _pointer_id := -1
var _pad_center := Vector2.ZERO
var _knob: Control
var _ring: Control
var _hint: Label
var _output := Vector2.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	resized.connect(_layout)
	_build_visuals()
	_layout()


func _build_visuals() -> void:
	_ring = Control.new()
	_ring.name = "Ring"
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ring)

	var ring_draw := _RingDraw.new()
	ring_draw.radius = pad_radius
	ring_draw.color = Color(0.08, 0.1, 0.14, 0.55)
	ring_draw.border_color = Color(0.35, 0.55, 0.75, 0.65)
	_ring.add_child(ring_draw)

	_knob = Control.new()
	_knob.name = "Knob"
	_knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_knob.custom_minimum_size = Vector2(knob_radius * 2.0, knob_radius * 2.0)
	add_child(_knob)

	var knob_draw := _KnobDraw.new()
	knob_draw.radius = knob_radius
	knob_draw.color = Color(0.55, 0.7, 0.9, 0.85)
	_knob.add_child(knob_draw)

	_hint = Label.new()
	_hint.name = "Hint"
	_hint.text = hint_text
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 10)
	_hint.add_theme_color_override("font_color", Color(0.75, 0.82, 0.9, 0.75))
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint)


func _layout() -> void:
	_pad_center = size * 0.5
	if _ring:
		_ring.position = _pad_center - Vector2(pad_radius, pad_radius)
		_ring.size = Vector2(pad_radius * 2.0, pad_radius * 2.0)
	if _hint:
		_hint.position = Vector2(0.0, size.y - 22.0)
		_hint.size = Vector2(size.x, 18.0)
	_reset_knob()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_press(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		if event.index == _pointer_id:
			_update_stick(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_handle_press(0, event.position, event.pressed)
	elif event is InputEventMouseMotion and _dragging and _pointer_id == 0:
		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_update_stick(event.position)


func _handle_press(pointer_id: int, local_pos: Vector2, pressed: bool) -> void:
	if pressed:
		if _dragging:
			return
		_dragging = true
		_pointer_id = pointer_id
		_update_stick(local_pos)
		accept_event()
	else:
		if pointer_id != _pointer_id:
			return
		_end_drag()
		accept_event()


func _update_stick(local_pos: Vector2) -> void:
	var offset := local_pos - _pad_center
	if offset.length() > pad_radius:
		offset = offset.normalized() * pad_radius
	_knob.position = _pad_center + offset - Vector2(knob_radius, knob_radius)
	if _hint:
		_hint.visible = false

	var norm := offset / pad_radius
	if norm.length() < deadzone:
		_output = Vector2.ZERO
	else:
		_output = norm.normalized() * ((norm.length() - deadzone) / (1.0 - deadzone))
	stick_changed.emit(_output)


func _end_drag() -> void:
	_dragging = false
	_pointer_id = -1
	_output = Vector2.ZERO
	_reset_knob()
	if _hint:
		_hint.visible = true
	stick_released.emit()
	stick_changed.emit(Vector2.ZERO)


func _reset_knob() -> void:
	if _knob:
		_knob.position = _pad_center - Vector2(knob_radius, knob_radius)


class _RingDraw extends Control:
	var radius: float = 60.0
	var color := Color(0.1, 0.1, 0.12, 0.5)
	var border_color := Color(0.4, 0.6, 0.8, 0.6)

	func _draw() -> void:
		var center := size * 0.5
		draw_circle(center, radius, color)
		draw_arc(center, radius, 0.0, TAU, 48, border_color, 2.0, true)


class _KnobDraw extends Control:
	var radius: float = 22.0
	var color := Color(0.6, 0.75, 0.95, 0.9)

	func _draw() -> void:
		draw_circle(size * 0.5, radius, color)
