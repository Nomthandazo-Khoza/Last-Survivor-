extends Node3D

var _gate_blocker: StaticBody3D
var _left_arm: Node3D
var _right_arm: Node3D
var _open_label: Label3D
var _is_open := false

func _ready() -> void:
	add_to_group("airport_gate")
	_left_arm = get_node_or_null("GateArmLeft") as Node3D
	_right_arm = get_node_or_null("GateArmRight") as Node3D
	_gate_blocker = get_node_or_null("GateBlocker") as StaticBody3D
	_open_label = get_node_or_null("GateLabel") as Label3D
	if GameManager.airport_boss_defeated:
		call_deferred("open_gate")

func open_gate() -> void:
	if _is_open:
		return
	_is_open = true

	if _gate_blocker and is_instance_valid(_gate_blocker):
		_gate_blocker.queue_free()
		_gate_blocker = null

	if _open_label:
		_open_label.text = "GATE OPEN — BOARD THE PLANE"
		_open_label.modulate = Color(0.35, 1.0, 0.55)

	var tween := create_tween()
	tween.set_parallel(true)
	if _left_arm:
		tween.tween_property(_left_arm, "rotation_degrees:y", -78.0, 0.9)
	if _right_arm:
		tween.tween_property(_right_arm, "rotation_degrees:y", 78.0, 0.9)
