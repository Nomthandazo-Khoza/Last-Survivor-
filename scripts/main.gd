extends Node3D

func _ready() -> void:
	_ensure_boarding_sequence()
	_ensure_pause_menu()
	if not GameManager.show_intro:
		call_deferred("_begin_without_intro")
		return
	GameManager.show_intro = false
	var intro_scene: PackedScene = load("res://scenes/IntroScreen.tscn") as PackedScene
	if intro_scene == null:
		GameManager.start_game()
		return
	get_tree().get_root().add_child(intro_scene.instantiate())

func _begin_without_intro() -> void:
	GameManager.start_game()

func _ensure_boarding_sequence() -> void:
	if has_node("BoardingSequence"):
		return
	var boarding := Node.new()
	boarding.name = "BoardingSequence"
	var script: GDScript = load("res://scripts/boarding_sequence.gd") as GDScript
	boarding.set_script(script)
	add_child(boarding)

func _ensure_pause_menu() -> void:
	if has_node("PauseMenu"):
		return
	var pause := CanvasLayer.new()
	pause.name = "PauseMenu"
	var script: GDScript = load("res://scripts/pause_menu.gd") as GDScript
	pause.set_script(script)
	add_child(pause)
