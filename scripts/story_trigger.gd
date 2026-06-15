extends Area3D

@export var speaker: String = "RADIO"
@export_multiline var story_line: String = ""

var _triggered := false

func _ready() -> void:
	collision_layer = 0
	collision_mask = StreetConstants.PLAYER_COLLISION_LAYER
	monitoring = true
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node3D) -> void:
	if _triggered or story_line.is_empty():
		return
	if not body.is_in_group("player"):
		return
	if not GameManager.game_active:
		return
	_triggered = true
	GameManager.show_story_beat(speaker, story_line)
