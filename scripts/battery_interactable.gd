extends StaticBody3D

var main = null
var collected := false

func interact():
	if collected or not GameManager.game_active:
		return
	collected = true
	print("Battery collected!")
	if main and main.has_method("collect_battery"):
		main.collect_battery()
	else:
		GameManager.collect_battery()
		var hud = get_tree().get_root().get_node_or_null("Main/HUD")
		if hud:
			hud.set_objective("OBJECTIVE: Activate the switch panel")
			hud.flash_screen(Color(1, 0.85, 0, 0.4))
	queue_free()
