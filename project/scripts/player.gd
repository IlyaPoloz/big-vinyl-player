extends CharacterBody3D

@export var walk_speed := 5.0
@export var run_speed := 9.0
@export var jump_velocity := 5.0
@export var acceleration := 10.0
@export var mouse_sensitivity := 0.0025

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var ray: RayCast3D = $Head/Camera3D/InteractRay

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var controls_enabled := false
var target: Node = null
var _spawn: Transform3D


func _ready() -> void:
	_spawn = global_transform


func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85.0), deg_to_rad(85.0))
	elif event.is_action_pressed("interact") and target != null:
		target.interact(self)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input := Vector2.ZERO
	if controls_enabled:
		input = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = jump_velocity

	var speed := run_speed if Input.is_action_pressed("sprint") else walk_speed
	var wish := (transform.basis * Vector3(input.x, 0.0, input.y)).normalized() * speed
	var blend := 1.0 - exp(-acceleration * delta) if is_on_floor() else 1.0 - exp(-2.0 * delta)
	velocity.x = lerp(velocity.x, wish.x, blend)
	velocity.z = lerp(velocity.z, wish.z, blend)
	move_and_slide()

	if global_position.y < -20.0:
		respawn()
	_find_target()


func _find_target() -> void:
	target = null
	if controls_enabled and ray.is_colliding():
		var hit := ray.get_collider()
		if hit != null and hit.has_method("interact"):
			target = hit


func get_prompt() -> String:
	if target != null and target.has_method("get_prompt"):
		return target.get_prompt()
	return ""


func respawn() -> void:
	global_transform = _spawn
	velocity = Vector3.ZERO


func look_at_angles(yaw_deg: float, pitch_deg: float) -> void:
	rotation.y = deg_to_rad(yaw_deg)
	head.rotation.x = deg_to_rad(pitch_deg)
