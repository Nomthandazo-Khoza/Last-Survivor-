class_name StoryTriggers
extends Object

static func build(parent: Node3D) -> void:
	_add_trigger(
		parent,
		Vector3(0, 1.5, -12.0),
		Vector3(14, 4, 6),
		"RADIO",
		"Control, this is Marcus. Survivors may be in the alleys. Car keys should be near the sedan — then straight north to Harven Airport."
	)
	_add_trigger(
		parent,
		Vector3(0, 1.5, StreetConstants.T_INTERSECTION_Z - 2.0),
		Vector3(14, 4, 6),
		"RADIO",
		"Junction ahead — stay on the main road. Side streets are blocked. Airport runway is straight north."
	)
	_add_trigger(
		parent,
		Vector3(0, 1.5, StreetConstants.T_INTERSECTION_Z + 90.0),
		Vector3(14, 4, 6),
		"RADIO",
		"Long haul north. Keep the pedal down — Harven Airport is still a ways out on this highway."
	)
	_add_trigger(
		parent,
		Vector3(0, 1.5, StreetConstants.T_INTERSECTION_Z + 190.0),
		Vector3(14, 4, 6),
		"RADIO",
		"Halfway up the strip. Stay on the main road — airport is still north."
	)
	_add_trigger(
		parent,
		Vector3(0, 1.5, StreetConstants.T_INTERSECTION_Z + 290.0),
		Vector3(14, 4, 6),
		"RADIO",
		"Airfield should be close. Watch for the gate guard — nothing gets through until that thing is down."
	)
	_add_trigger(
		parent,
		Vector3(0, 1.5, StreetConstants.BOSS_SPAWN_Z - 3.0),
		Vector3(16, 4, 8),
		"RADIO",
		"Something big is on the gate. Drop the guard, then push through to the plane!"
	)
	_add_trigger(
		parent,
		Vector3(0, 1.5, StreetConstants.AIRPORT_GATE_Z - 4.0),
		Vector3(14, 4, 6),
		"MARCUS",
		"Runway in sight. Clear the guard, get through the gate, and board that plane."
	)


static func _add_trigger(
	parent: Node3D,
	pos: Vector3,
	size: Vector3,
	speaker: String,
	line: String
) -> void:
	var area := Area3D.new()
	area.name = "StoryTrigger"
	area.position = pos
	var script: GDScript = load("res://scripts/story_trigger.gd") as GDScript
	area.set_script(script)
	area.set("speaker", speaker)
	area.set("story_line", line)
	var col := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	col.shape = box
	area.add_child(col)
	parent.add_child(area)
