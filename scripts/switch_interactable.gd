extends StaticBody3D

var main = null
var switch_id := "switch_01"
var activated := false

func get_interact_prompt() -> String:
	if activated:
		return "Switch already activated"
	return "Press E to activate engine switch"

func interact():
	if activated or not GameManager.game_active:
		return
	activated = true
	print("Switch activated: ", switch_id)
	if main and main.has_method("activate_switch"):
		main.activate_switch(switch_id)
	else:
		GameManager.activate_switch(switch_id)
	_turn_green()

func _turn_green() -> void:
	var green_mat := StandardMaterial3D.new()
	green_mat.albedo_color = Color(0.0, 0.85, 0.2)
	green_mat.emission_enabled = true
	green_mat.emission = Color(0.0, 1.0, 0.35)
	green_mat.emission_energy_multiplier = 4.0
	var mesh := get_node_or_null("Mesh") as MeshInstance3D
	if mesh:
		mesh.material_override = green_mat
