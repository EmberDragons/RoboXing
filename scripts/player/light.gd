extends Camera3D
@export var light_r: SpotLight3D
@export var light_l: SpotLight3D
@export var RayCast: RayCast3D
@export var speed_rotation : float = 0.05

@export var skip_frames:int = 5
var frame: int = 0

var aim_point: Vector3
var current_point : Vector3

func _process(delta: float) -> void:
	frame+=1
	if (frame == skip_frames): #we only do this some frames not all of them
		frame = 0
		
		if RayCast.is_colliding(): #get the raycast point
			aim_point = RayCast.get_collision_point()
			if current_point == null:
				current_point = aim_point
	
	current_point = lerp(current_point, aim_point, delta*speed_rotation)
	if (distance(current_point-aim_point)<0.2):
		current_point = aim_point
	
	light_r.look_at(current_point)
	light_l.look_at(current_point)

func distance(vec:Vector3) -> float:
	return sqrt(vec.x**2+vec.y**2+vec.z**2)
