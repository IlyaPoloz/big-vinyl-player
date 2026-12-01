extends StaticBody3D

@export var target: Node
@export var method := "toggle"
@export var prompt := "Lietot"

var _click: AudioStreamPlayer3D


func _ready() -> void:
	_click = AudioStreamPlayer3D.new()
	_click.stream = preload("res://assets/audio/click.wav")
	_click.unit_size = 6.0
	add_child(_click)


func get_prompt() -> String:
	if target != null and target.has_method("prompt_for"):
		return target.prompt_for(name)
	return prompt


func interact(_by: Node) -> void:
	_click.play()
	if target != null and target.has_method(method):
		target.call(method)
