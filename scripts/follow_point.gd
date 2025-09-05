extends Camera3D

@export var point : Node3D

func _process(delta: float) -> void:
	global_position = point.global_position
	global_rotation = point.global_rotation
