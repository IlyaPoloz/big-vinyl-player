extends PathFollow3D

@export var max_speed := 9.0
@export var corner_speed := 5.5
@export var acceleration := 3.0
@export var braking := 6.0
@export var traffic_light: Node
@export var stop_line: Node3D
@export var player: Node3D
@export var half_length := 2.2

@onready var path: Path3D = get_parent()
@onready var body: Node3D = $Truck
@onready var engine: AudioStreamPlayer3D = $Truck/Engine

var speed := 0.0
var stop_offset := 0.0
var _wheels: Array[Node] = []


func _ready() -> void:
	stop_offset = path.curve.get_closest_offset(path.to_local(stop_line.global_position)) - half_length
	_wheels = body.find_children("wheel-*", "", true, false)
	var wav := engine.stream as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = wav.data.size() / 2
	engine.play()


func _physics_process(delta: float) -> void:
	var length := path.curve.get_baked_length()
	var target := max_speed

	var here := path.curve.sample_baked(progress)
	var ahead := path.curve.sample_baked(fposmod(progress + 6.0, length))
	var ahead2 := path.curve.sample_baked(fposmod(progress + 12.0, length))
	if (ahead - here).normalized().dot((ahead2 - ahead).normalized()) < 0.97:
		target = corner_speed

	var to_line := fposmod(stop_offset - progress, length)
	if traffic_light and not traffic_light.cars_may_go() and to_line < 30.0:
		if not (traffic_light.is_yellow() and to_line < 3.0):
			target = min(target, sqrt(2.0 * 2.5 * max(to_line - 0.2, 0.0)))

	if player:
		var local := body.global_transform.affine_inverse() * player.global_position
		if local.z < -1.0 and local.z > -10.0 and abs(local.x) < 2.3 and abs(local.y) < 3.0:
			target = 0.0

	speed = move_toward(speed, target, (acceleration if target > speed else braking) * delta)
	progress += speed * delta

	for w in _wheels:
		w.rotate_x(-speed * delta / 0.45)
	engine.pitch_scale = 0.7 + 0.8 * speed / max_speed
