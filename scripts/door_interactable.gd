extends StaticBody3D

var main = null
var is_locked := true

func get_interact_prompt() -> String:
	if GameManager.check_door_unlock():
		return "Press E to escape"
	return "Door LOCKED — activate the BLUE switch first (right wall)"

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
			hud.set_objective("LOCKED! Go to the BLUE switch on the RIGHT wall, then return here.")
			hud.show_prompt("Door locked — activate the blue switch first!")
			hud.flash_screen(Color(1, 0.2, 0.1, 0.6))
