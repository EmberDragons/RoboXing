extends Node3D

enum Axis {Z,Y,X}

@export var Axis_used:Axis
@export var is_not_rigidbody:bool
@export var handle_max_rot:float = 60

@onready var rotation_pt: Node3D = $rotation_pt
@export var inverse:bool = false

@export var arm:Node3D = null
@export var arm_extent:Node3D = null
@export var leg:Node3D = null

@export var SPEED:float = 0.05
@export var rotate_strength:float = 2.5

@export var inside_angle:float = -60
@export var death_zone:float = 1

@export var animation : AnimationPlayer

var current_angle:float = 0


var current_val:float = 0

var current_rot:float = 0


func _physics_process(delta: float) -> void:
	calculate_arm_velocity(delta)

func _process(delta: float) -> void:
	current_val = current_rot/handle_max_rot #we set up our current value between -1 and 1 for the arm rot
	
	#set the axis of the handle
	if Axis_used == Axis.Z:
		rotation_pt.rotation_degrees.z = clamp(lerpf(rotation_pt.rotation_degrees.z,current_rot,delta*3), -handle_max_rot, handle_max_rot)
	if Axis_used == Axis.Y:
		rotation_pt.rotation_degrees.y = clamp(lerpf(rotation_pt.rotation_degrees.y,current_rot,delta*3), -handle_max_rot, handle_max_rot)
	if Axis_used == Axis.X:
		rotation_pt.rotation_degrees.x = clamp(lerpf(rotation_pt.rotation_degrees.x,current_rot,delta*3), -handle_max_rot, handle_max_rot)

func calculate_rot(vec:Vector3):
	#calculate axis
	if Axis_used == Axis.Z:
		current_rot -= vec.x*rotate_strength
	if Axis_used == Axis.Y:
		current_rot += vec.y*rotate_strength
	if Axis_used == Axis.X:
		current_rot += vec.z*rotate_strength
	current_rot = clamp(current_rot,-handle_max_rot,handle_max_rot)

func button_pressed():
	animation.play("pressed")
	arm.boosted = true
	arm.turn_off_boost(0.6*(1+(current_val)))
	current_rot = handle_max_rot * (2*float(inverse)-1) #genius level math i swear

func calculate_arm_velocity(delta):
	if (arm != null):
		if (inverse == true):
			current_val = -current_val
		if (is_not_rigidbody):#allow us to rotate without collisions
			var angl:float = (current_val)*deg_to_rad(inside_angle)
			arm.rotation.z = angl
		else: #allow us to rotate while still having collisions
			var angl:float = (current_val+1)/2*deg_to_rad(inside_angle)
			#arm rotation
			if (arm.rotation.z<angl):
				arm.angular_velocity=Vector3(0,-SPEED,0)
			if (arm.rotation.z>angl):
				arm.angular_velocity=Vector3(0,SPEED,0)
			#befor_arm rotation
			if (arm_extent!=null):
				var ex_angl:float = -angl
				if (arm_extent.rotation.z<ex_angl):
					arm_extent.angular_velocity=Vector3(0,-SPEED,0)
				if (arm_extent.rotation.z>ex_angl):
					arm_extent.angular_velocity=Vector3(0,SPEED,0)

func calculate_leg_velocity(delta):
	if (leg != null):
		if (inverse == true):
			current_val = -current_val
		var angl:float = (current_val)*deg_to_rad(inside_angle)
		arm.rotation.z = angl
