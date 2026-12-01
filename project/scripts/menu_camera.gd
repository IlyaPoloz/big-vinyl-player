extends Camera3D

@export var center := Vector3(0, 3.5, 0)
@export var radius := 36.0
@export var height := 15.0
@export var speed := 0.06
@export var angle := 0.55


func _process(delta: float) -> void:
	if not current:
		return
	angle += speed * delta
	position = center + Vector3(sin(angle) * radius, height, cos(angle) * radius)
	var forward := (center - position).normalized()
	var right := forward.cross(Vector3.UP).normalized()
	look_at(center - right * 9.0)
