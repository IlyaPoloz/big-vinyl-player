extends Node3D

const RPM := [33.333, 45.0, 78.0]
const RPM_TEXT := ["33 1/3", "45", "78"]
const KNOB_ANGLE := [0.0, -30.0, -60.0]

@export var slow_down := 16.0
@export var arm_rest_angle := 27.95
@export var start_playing := true

@onready var model: Node3D = $Model
@onready var platter_body: AnimatableBody3D = $PlatterBody
@onready var tonearm_body: AnimatableBody3D = $TonearmBody
@onready var music: AudioStreamPlayer3D = $Music
@onready var interior_lights: Node3D = $InteriorLights

var playing := false
var speed_index := 0
var lights_on := true
var spin := 0.0
var _arm_tween: Tween
var _music_pos := 0.0
var _led_material: StandardMaterial3D
var _panel_material: StandardMaterial3D
var _blink := 0.0


func _ready() -> void:
	var wav := music.stream as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = wav.data.size() / 2
	_led_material = _own_material(model.get_node("PowerLED"))
	_panel_material = _own_material(model.get_node("CeilingLight_1"))
	for i in range(2, 5):
		model.get_node("CeilingLight_%d" % i).material_override = _panel_material
	tonearm_body.rotation.y = deg_to_rad(arm_rest_angle)
	_set_led(false)
	if start_playing:
		start(true)


func _own_material(mesh: MeshInstance3D) -> StandardMaterial3D:
	var m := mesh.get_active_material(0).duplicate() as StandardMaterial3D
	mesh.material_override = m
	return m


func toggle() -> void:
	_press_button()
	if playing:
		stop()
	else:
		start()


func start(instant := false) -> void:
	playing = true
	_set_led(true)
	if instant:
		tonearm_body.rotation.y = 0.0
		spin = _target_spin()
		music.play()
		return
	_move_arm(0.0, func(): music.play(_music_pos))


func stop() -> void:
	playing = false
	_set_led(false)
	_music_pos = music.get_playback_position()
	music.stop()
	_move_arm(deg_to_rad(arm_rest_angle), Callable())


func cycle_speed() -> void:
	speed_index = (speed_index + 1) % RPM.size()
	var knob: Node3D = model.get_node("SpeedKnobPivot")
	create_tween().tween_property(knob, "rotation:y", deg_to_rad(KNOB_ANGLE[speed_index]), 0.4) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func toggle_lights() -> void:
	lights_on = not lights_on
	interior_lights.visible = lights_on
	_panel_material.emission_enabled = lights_on


func prompt_for(part: String) -> String:
	match part:
		"StartButtonUse":
			return "Apturēt atskaņotāju" if playing else "Ieslēgt atskaņotāju"
		"SpeedKnobUse":
			return "Mainīt ātrumu: %s → %s apgr./min" % [RPM_TEXT[speed_index], RPM_TEXT[(speed_index + 1) % 3]]
		"LightSwitchUse":
			return "Izslēgt gaismu" if lights_on else "Ieslēgt gaismu"
	return "Lietot"


func status_text() -> String:
	if playing:
		return "Atskaņo · %s apgr./min" % RPM_TEXT[speed_index]
	return "Apturēts"


func _physics_process(delta: float) -> void:
	var target := _target_spin() if playing else 0.0
	spin = move_toward(spin, target, 0.25 * delta)
	platter_body.rotate_y(-spin * delta)
	if music.playing:
		music.pitch_scale = clamp(spin / (RPM[0] * TAU / 60.0 / slow_down), 0.3, 3.0)


func _process(delta: float) -> void:
	_blink += delta
	model.get_node("BoardLED_3").visible = not playing or fmod(_blink, 0.6) < 0.3


func _target_spin() -> float:
	return RPM[speed_index] * TAU / 60.0 / slow_down


func _move_arm(angle: float, done: Callable) -> void:
	if _arm_tween:
		_arm_tween.kill()
	_arm_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_arm_tween.tween_property(tonearm_body, "position:y", 0.45, 0.6)
	_arm_tween.tween_property(tonearm_body, "rotation:y", angle, 2.2).set_trans(Tween.TRANS_SINE)
	_arm_tween.tween_property(tonearm_body, "position:y", 0.0, 0.8)
	if done.is_valid():
		_arm_tween.tween_callback(done)


func _press_button() -> void:
	var b: Node3D = model.get_node("StartButtonPivot")
	var t := create_tween()
	t.tween_property(b, "position:y", b.position.y - 0.08, 0.08)
	t.tween_property(b, "position:y", b.position.y, 0.15)


func _set_led(on: bool) -> void:
	_led_material.emission_enabled = on
	_led_material.albedo_color = Color(1.0, 0.45, 0.08) if on else Color(0.25, 0.12, 0.05)
