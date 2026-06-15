extends StaticBody3D

var main = null
var activated := false

func get_interact_prompt() -> String:
	if activated:
		return "Fuse box already active"
	if GameManager.batteries_collected < GameManager.BATTERIES_REQUIRED:
		return "Need 2 batteries first (%d/2)" % GameManager.batteries_collected
	return "Press E to activate fuse box"

func interact():
	if activated or not GameManager.game_active:
		return
	if GameManager.batteries_collected < GameManager.BATTERIES_REQUIRED:
		var hud = get_tree().get_root().get_node_or_null("Main/HUD")
		if hud:
			hud.show_prompt("Collect both batteries first!")
			hud.flash_screen(Color(1, 0.3, 0.1, 0.5))
		return
	activated = true
	print("Fuse box activated!")
	if main and main.has_method("activate_switch"):
		main.activate_switch("fuse_01")
	else:
		GameManager.activate_switch("fuse_01")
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
