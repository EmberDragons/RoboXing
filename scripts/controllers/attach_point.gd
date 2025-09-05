extends RigidBody3D

@export var point:Node3D

@export var death_zone:float = 0.05
@export var SPEED:float = 50

#speed calculation (for button hit)
var speed:float = 0.0
var boosted:bool = false

var previous_pos:Vector3

func _ready() -> void:
	previous_pos = global_position

func _physics_process(delta: float) -> void:
	#speed calculation
	speed = distance(global_position-previous_pos)
	if (boosted): #we have launched a punch
		speed = speed*3.5 + 1.5
	
	previous_pos = global_position
	
	var vec:Vector3 = Vector3(point.global_position.x-global_position.x,point.global_position.y-global_position.y,point.global_position.z-global_position.z)
	var dist:float = distance(vec)
	
	if dist>death_zone:
		#we move towards the point
		linear_velocity = vec*SPEED
	else:
		linear_velocity =Vector3.ZERO

func distance(vec:Vector3) -> float:
	return sqrt(vec.x**2+vec.y**2+vec.z**2)

func turn_off_boost(time: float) -> void:
	await get_tree().create_timer(time).timeout
	boosted = false
