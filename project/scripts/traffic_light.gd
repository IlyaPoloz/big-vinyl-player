extends Node3D

enum Phase { CAR_GREEN, CAR_YELLOW, ALL_RED, WALK, WALK_BLINK, CAR_READY }
const DURATION := {
	Phase.CAR_GREEN: 14.0, Phase.CAR_YELLOW: 3.0, Phase.ALL_RED: 1.5,
	Phase.WALK: 8.0, Phase.WALK_BLINK: 3.0, Phase.CAR_READY: 1.5,
}
const LAMP_COLORS := {
	"CarRed": Color(1.0, 0.08, 0.05), "CarYellow": Color(1.0, 0.65, 0.05), "CarGreen": Color(0.1, 1.0, 0.3),
	"WalkRed": Color(1.0, 0.08, 0.05), "WalkGreen": Color(0.1, 1.0, 0.3),
}

var phase := Phase.CAR_GREEN
var time_left := 14.0
var button_pressed := false
var _lamps := {}
var _beep: AudioStreamPlayer3D
var _beep_timer := 0.0


func _ready() -> void:
	for pole in get_children():
		for lamp in pole.find_children("*", "MeshInstance3D"):
			if LAMP_COLORS.has(String(lamp.name)):
				var m := StandardMaterial3D.new()
				m.albedo_color = LAMP_COLORS[String(lamp.name)].darkened(0.75)
				m.emission = LAMP_COLORS[String(lamp.name)]
				m.emission_energy_multiplier = 3.0
				lamp.material_override = m
				_lamps.get_or_add(String(lamp.name), []).append(m)
	_beep = AudioStreamPlayer3D.new()
	_beep.stream = preload("res://assets/audio/beep.wav")
	_beep.unit_size = 8.0
	_beep.volume_db = -6.0
	add_child(_beep)
	_show()


func _process(delta: float) -> void:
	time_left -= delta
	if time_left <= 0.0:
		_next()
	if phase == Phase.WALK or phase == Phase.WALK_BLINK:
		_beep_timer -= delta
		if _beep_timer <= 0.0:
			_beep_timer = 0.5 if phase == Phase.WALK_BLINK else 1.0
			_beep.global_position = get_child(0).global_position
			_beep.play()
	if phase == Phase.WALK_BLINK:
		_light("WalkGreen", fmod(time_left, 0.5) > 0.25)


func _next() -> void:
	phase = ((phase + 1) % Phase.size()) as Phase
	time_left = DURATION[phase]
	if phase == Phase.CAR_GREEN:
		button_pressed = false
	_show()


func set_phase(p: Phase) -> void:
	phase = p
	time_left = DURATION[p]
	_show()


func _show() -> void:
	_light("CarRed", phase in [Phase.ALL_RED, Phase.WALK, Phase.WALK_BLINK, Phase.CAR_READY])
	_light("CarYellow", phase in [Phase.CAR_YELLOW, Phase.CAR_READY])
	_light("CarGreen", phase == Phase.CAR_GREEN)
	_light("WalkRed", not (phase in [Phase.WALK, Phase.WALK_BLINK]))
	_light("WalkGreen", phase in [Phase.WALK, Phase.WALK_BLINK])


func _light(lamp: String, on: bool) -> void:
	for m in _lamps.get(lamp, []):
		m.emission_enabled = on
		m.albedo_color = LAMP_COLORS[lamp] if on else LAMP_COLORS[lamp].darkened(0.8)


func request_crossing() -> void:
	if phase == Phase.CAR_GREEN and not button_pressed:
		button_pressed = true
		time_left = min(time_left, 3.0)


func prompt_for(_part: String) -> String:
	if phase == Phase.WALK or phase == Phase.WALK_BLINK:
		return "Zaļā gaisma - var iet pāri ielai"
	if button_pressed:
		return "Poga nospiesta, gaidi zaļo gaismu"
	return "Nospiest gājēju pogu"


func cars_may_go() -> bool:
	return phase == Phase.CAR_GREEN


func is_yellow() -> bool:
	return phase == Phase.CAR_YELLOW
