extends StaticBody3D

var main = null
var is_locked := true

func get_interact_prompt() -> String:
	if GameManager.check_door_unlock():
		return "Press E to escape"
	return "Exit LOCKED — need 2 batteries, fuse box, and both switches"

func interact():
	if not GameManager.game_active:
		return
	if not is_locked:
		return

	if GameManager.check_door_unlock():
		is_locked = false
		GameManager.win_game()
	else:
		print("Door locked. Batteries: ", GameManager.batteries_collected, " Switches: ", GameManager.switches_activated)
		var hud = get_tree().get_root().get_node_or_null("Main/HUD")
		if hud:
			if main and main.has_method("_update_objective"):
				main._update_objective(hud)
			hud.show_prompt("Locked — collect batteries, fuse box, and engine switches!")
			hud.flash_screen(Color(1, 0.2, 0.1, 0.6))
