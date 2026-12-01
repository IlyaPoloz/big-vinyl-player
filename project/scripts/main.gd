extends Node3D

enum State { MENU, PLAYING, PAUSED }

@onready var player: CharacterBody3D = $Player
@onready var hud: CanvasLayer = $HUD
@onready var menu_camera: Camera3D = $MenuCamera
@onready var turntable: Node3D = $Turntable
@onready var traffic_light: Node3D = $Crossing/TrafficLight
@onready var car: PathFollow3D = $CarPath/CarFollow

var state := State.MENU
var touring := false


func _ready() -> void:
	hud.start_pressed.connect(_play)
	hud.resume_pressed.connect(_play)
	hud.menu_pressed.connect(_to_menu)
	hud.quit_pressed.connect(func(): get_tree().quit())
	hud.sensitivity_changed.connect(func(v): player.mouse_sensitivity = v)
	_to_menu()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--tour="):
			_tour(arg.trim_prefix("--tour="))


func _to_menu() -> void:
	state = State.MENU
	get_tree().paused = false
	player.controls_enabled = false
	player.respawn()
	menu_camera.current = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.show_menu()


func _play() -> void:
	state = State.PLAYING
	get_tree().paused = false
	player.controls_enabled = true
	player.camera.current = true
	if not touring:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hud.show_game()


func _pause() -> void:
	state = State.PAUSED
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.show_pause()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		if state == State.PLAYING:
			_pause()
		elif state == State.PAUSED:
			_play()
	elif event.is_action_pressed("screenshot"):
		_screenshot()
	elif event.is_action_pressed("toggle_help") and state != State.MENU:
		hud.toggle_help()


func _process(_delta: float) -> void:
	if state == State.PLAYING:
		hud.set_prompt(player.get_prompt())
		hud.set_status(turntable.status_text())
		if not touring and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			_pause()


func _screenshot() -> void:
	if OS.has_feature("web"):
		hud.toast("Ekrānuzņēmumi pieejami datora versijā")
		return
	var dir := "user://ekranuznemumi"
	DirAccess.make_dir_recursive_absolute(dir)
	var path := "%s/%s.png" % [dir, Time.get_datetime_string_from_system().replace(":", "-")]
	get_viewport().get_texture().get_image().save_png(path)
	hud.toast("Ekrānuzņēmums saglabāts: " + ProjectSettings.globalize_path(path))


func _tour(dir: String) -> void:
	touring = true
	DirAccess.make_dir_recursive_absolute(dir)
	await _wait(3.0)
	await _shot(dir + "/01_sakums.png")

	_play()
	traffic_light.set_phase(traffic_light.Phase.WALK)
	car.progress = car.stop_offset - 2.0
	car.speed = 0.0
	_place(Vector3(-2.2, 0.15, 27.3), Vector3(-3.3, 1.05, 25.25))
	await _wait(1.5)
	await _shot(dir + "/02_luksofors.png")

	traffic_light.set_phase(traffic_light.Phase.CAR_GREEN)
	car.progress = car.stop_offset - 14.0
	car.speed = 8.0
	_place(Vector3(3.0, 0.15, 32.0), Vector3(0.0, 5.0, 0.0))
	await _wait(1.2)
	await _shot(dir + "/03_iela.png")

	_place(Vector3(10.2, 4.1, -1.0), Vector3(1.5, 5.4, 1.5))
	await _wait(1.0)
	await _shot(dir + "/04_virsma.png")

	var c: Vector3 = turntable.get_node("PlatterBody").global_position
	_place(c + Vector3(-3.4, 5.5, 2.6), turntable.get_node("Model/TonearmPivot/CartridgeBody").global_position)
	await _wait(0.4)
	_aim(turntable.get_node("Model/TonearmPivot/Headshell").global_position + Vector3(0, -0.4, 0))
	await _shot(dir + "/05_uz_plates.png")

	_place(Vector3(-0.6, 1.35, 5.9), Vector3(-2.6, 2.3, -0.2))
	await _wait(1.0)
	await _shot(dir + "/06_iekspuse.png")

	hud.toggle_help()
	await _wait(0.3)
	await _shot(dir + "/07_vadiba.png")
	get_tree().quit()


func _place(pos: Vector3, look_target: Vector3) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	_aim(look_target)


func _aim(look_target: Vector3) -> void:
	var eye: Vector3 = player.camera.global_position
	var d := look_target - eye
	var yaw := atan2(-d.x, -d.z)
	var pitch := atan2(d.y, Vector2(d.x, d.z).length())
	player.look_at_angles(rad_to_deg(yaw), rad_to_deg(pitch))


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(path: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(path)
	print("TOUR saved ", path)
