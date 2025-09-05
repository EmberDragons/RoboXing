extends RayCast3D

#this script is used to detect buttons or joystick
@export var end_point:Node3D #the end of the raycast
@onready var camera: Camera3D = $".."
var object_hit = null

var object_hold:bool = false
var max_dist:float = 3.5

var last_pos: Vector3


func _input(event: InputEvent) -> void:
	if (event.is_action("click")):
		if is_colliding():
			if object_hit==null:
				last_pos = end_point.global_position
			object_hit = get_collider()
			object_hold = true

func _physics_process(delta: float):
	#check if we stopped holding
	if object_hit and ( Input.is_action_just_released("click") or distance(object_hit.global_position, end_point.global_position)>max_dist):
		object_hit = null
	if object_hit != null:
		if object_hit.is_in_group("button"):
			press_button()
		else:
			#we update its pos
			update_pos()
	else:
		if (object_hold):
			#we release the object
			object_hold=false
			#animation....



func update_pos():
	var vec:Vector3 = Vector3(end_point.global_position.x - object_hit.global_position.x, 
		end_point.global_position.y - object_hit.global_position.y, end_point.global_position.z - object_hit.global_position.z) 
	
	var parent = object_hit.get_parent().get_parent()
	parent.calculate_rot(vec)

func distance(a:Vector3,b:Vector3) -> float:
	var dist = sqrt((b.x-a.x)**2+(b.y-a.y)**2+(b.z-a.z)**2)
	return dist

func press_button() -> void:
	var parent = object_hit.get_parent()
	parent.button_pressed()
