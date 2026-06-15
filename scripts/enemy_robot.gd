extends CharacterBody3D

enum State { PATROL, CHASE, ATTACK }

const PATROL_SPEED := 2.0
const CHASE_SPEED := 5.0
const GRAVITY := 9.8
const DETECTION_RANGE := 8.0
const ATTACK_RANGE := 1.5
const ATTACK_DAMAGE := 10.0
const ATTACK_COOLDOWN := 1.5

var state := State.PATROL
var patrol_points: Array[Vector3] = []
var current_patrol := 0
var player: Node3D = null
var health := 100.0
var attack_timer := 0.0
var hud = null

@onready var mesh: MeshInstance3D = $MeshInstance3D

func _ready() -> void:
	await get_tree().process_frame
	player = get_tree().get_root().get_node_or_null("Main/Player")
	hud = get_tree().get_root().get_node_or_null("Main/HUD")
	_setup_patrol_points()
	_set_color(Color(0.2, 0.4, 1.0))

func _setup_patrol_points() -> void:
	var base := global_position
	patrol_points = [
		base + Vector3(3, 0, 0),
		base + Vector3(3, 0, 3),
		base + Vector3(-3, 0, 3),
		base + Vector3(-3, 0, 0),
	]

func _physics_process(delta: float) -> void:
	if not GameManager.game_active:
		return

	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	else:
		velocity.y = 0.0

	attack_timer -= delta

	match state:
		State.PATROL:
			_do_patrol(delta)
			_check_detection()
		State.CHASE:
			_do_chase(delta)
			_check_attack()
		State.ATTACK:
			_do_attack(delta)

	move_and_slide()

func _do_patrol(_delta: float) -> void:
	if patrol_points.is_empty():
		return
	var target := patrol_points[current_patrol]
	target.y = global_position.y
	var dir := target - global_position
	if dir.length() < 0.5:
		current_patrol = (current_patrol + 1) % patrol_points.size()
	else:
		dir = dir.normalized()
		velocity.x = dir.x * PATROL_SPEED
		velocity.z = dir.z * PATROL_SPEED
		mesh.rotation.y = lerp_angle(mesh.rotation.y, atan2(dir.x, dir.z), 0.1)
	_set_color(Color(0.2, 0.4, 1.0))

func _check_detection() -> void:
	if not player:
		return
	var dist := global_position.distance_to(player.global_position)
	if dist < DETECTION_RANGE:
		state = State.CHASE
		print("Robot detected player!")
		if hud:
			hud.show_prompt("WARNING: Robot detected you!")

func _do_chase(_delta: float) -> void:
	if not player:
		return
	var dist := global_position.distance_to(player.global_position)
	if dist > DETECTION_RANGE * 1.5:
		state = State.PATROL
		return
	var dir := player.global_position - global_position
	dir.y = 0.0
	dir = dir.normalized()
	velocity.x = dir.x * CHASE_SPEED
	velocity.z = dir.z * CHASE_SPEED
	mesh.rotation.y = lerp_angle(mesh.rotation.y, atan2(dir.x, dir.z), 0.15)
	_set_color(Color(1.0, 0.1, 0.1))

func _check_attack() -> void:
	if not player:
		return
	var dist := global_position.distance_to(player.global_position)
	if dist < ATTACK_RANGE:
		state = State.ATTACK

func _do_attack(_delta: float) -> void:
	if not player:
		return
	var dist := global_position.distance_to(player.global_position)
	if dist > ATTACK_RANGE * 1.5:
		state = State.CHASE
		return
	velocity.x = 0.0
	velocity.z = 0.0
	if attack_timer <= 0.0:
		attack_timer = ATTACK_COOLDOWN
		_deal_damage()
	_set_color(Color(1.0, 1.0, 1.0))

func _deal_damage() -> void:
	GameManager.take_damage(ATTACK_DAMAGE)
	print("Robot attacked! Health: ", GameManager.player_health)
	if hud:
		hud.flash_screen(Color(1, 0, 0, 0.3))

func _set_color(color: Color) -> void:
	var mat := mesh.material_override as StandardMaterial3D
	if mat == null:
		mat = StandardMaterial3D.new()
		mesh.material_override = mat
	mat.albedo_color = color
	mat.emission_enabled = true
	mat.emission = color
	mat.emission_energy_multiplier = 0.5

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		print("Robot destroyed!")
		queue_free()
