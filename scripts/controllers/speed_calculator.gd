extends CSGSphere3D

var speed:float = 0.0
var previous_pos:Vector3

func _ready() -> void:
	previous_pos = global_position

func _physics_process(delta: float) -> void:
	speed = distance(global_position-previous_pos)

func distance(vec:Vector3) -> float:
	return sqrt(vec.x**2+vec.y**2+vec.z**2)
