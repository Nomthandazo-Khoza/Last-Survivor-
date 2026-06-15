extends CanvasLayer

const STORY_LINES: Array[String] = [
	"City of Harven, 2031.",
	"",
	"Three days ago a viral outbreak swept through the city.",
	"Most didn't make it.",
	"You did.",
	"",
	"Your name is Marcus Cole.",
	"Former soldier. Now just trying to survive.",
	"",
	"Word on the radio:",
	"A rescue plane leaves Harven Airport at 06:00.",
	"It's the last one.",
	"",
	"There are people still alive out there.",
	"You can't leave them behind.",
	"",
	"You have 45 minutes.",
	"",
	"Follow the main road north.",
	"The airport is your only way out.",
]

const TYPE_SPEED := 0.035
const LINE_PAUSE := 0.35

var current_line := 0
var current_char := 0
var typing := false
var done := false
var displayed_text := ""

var bg: ColorRect
var text_label: Label
var skip_label: Label
var location_label: Label

func _ready() -> void:
	layer = 100
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_build_ui()
	await get_tree().process_frame
	_start_typing()

func _build_ui() -> void:
	bg = ColorRect.new()
	bg.name = "Background"
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color(0.0, 0.0, 0.0, 1.0)
	add_child(bg)

	location_label = Label.new()
	location_label.name = "LocationLabel"
	location_label.text = "HARVEN CITY — DAY 3"
	location_label.add_theme_font_size_override("font_size", 13)
	location_label.add_theme_color_override("font_color", Color(0.8, 0.2, 0.2))
	location_label.position = Vector2(40, 40)
	add_child(location_label)

	var line := ColorRect.new()
	line.position = Vector2(40, 62)
	line.size = Vector2(200, 2)
	line.color = Color(0.8, 0.1, 0.1, 0.8)
	add_child(line)

	text_label = Label.new()
	text_label.name = "StoryText"
	text_label.set_anchors_preset(Control.PRESET_CENTER)
	text_label.position = Vector2(-400, -200)
	text_label.size = Vector2(800, 400)
	text_label.add_theme_font_size_override("font_size", 22)
	text_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.85))
	text_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	text_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD
	add_child(text_label)

	skip_label = Label.new()
	skip_label.name = "SkipLabel"
	skip_label.text = "Press any key to skip"
	skip_label.add_theme_font_size_override("font_size", 13)
	skip_label.add_theme_color_override("font_color", Color(0.4, 0.4, 0.4))
	skip_label.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	skip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skip_label.position = Vector2(0, -40)
	add_child(skip_label)

func _start_typing() -> void:
	typing = true
	current_line = 0
	current_char = 0
	displayed_text = ""
	text_label.text = ""
	_type_next()

func _type_next() -> void:
	if not typing:
		return

	if current_line >= STORY_LINES.size():
		_finish()
		return

	var line: String = STORY_LINES[current_line]
	if current_char < line.length():
		displayed_text += line[current_char]
		current_char += 1
		text_label.text = displayed_text
		await get_tree().create_timer(TYPE_SPEED).timeout
		_type_next()
		return

	displayed_text += "\n"
	text_label.text = displayed_text
	current_line += 1
	current_char = 0
	await get_tree().create_timer(LINE_PAUSE).timeout
	_type_next()

func _finish() -> void:
	typing = false
	done = true
	skip_label.text = "Press any key to continue"

func _skip_to_end() -> void:
	if done:
		return
	typing = false
	var parts: PackedStringArray = []
	for story_line in STORY_LINES:
		parts.append(story_line)
	displayed_text = "\n".join(parts)
	text_label.text = displayed_text
	current_line = STORY_LINES.size()
	_finish()

func _go_to_game() -> void:
	GameManager.start_game()
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	queue_free()

func _input(event: InputEvent) -> void:
	if done:
		if (event is InputEventKey and event.pressed and not event.echo) or \
				(event is InputEventMouseButton and event.pressed):
			_go_to_game()
		return

	if (event is InputEventKey and event.pressed and not event.echo) or \
			(event is InputEventMouseButton and event.pressed):
		_skip_to_end()
