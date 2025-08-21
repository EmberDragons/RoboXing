extends CharacterBody3D

@export var SPEED:float = 1.0
@export var acc_speed:float = 1.0

@export var camera:Camera3D
@export var CAM_SPEED:float = 0.05

@export var friction:float = 0.8 #works by multiplying the speed until it reaches 0
@export var m_movement_start:float = 0.05 #minimum of speed for the mvt to act

#---------------------------- SREENSHAKE ------------------------------------
@export var randomStrength: float = 0.01
@export var shakeFade: float = 2.5

var rng = RandomNumberGenerator.new()
var shake_strength : float = 0.0
var shake_strength_plus : float = 0.0


var max_angle_x:int = 75

var direction:float = 0:
	set(val): # makes sure that the value is not too high or too low
		direction = clampf(val,-1.0,1.0)
		
var based_cam_fov:float
var max_cam_fov:float = 110.0
var fov_change_speed:float = 2.0

var has_stopped:bool = true

func _ready() -> void:
	based_cam_fov = camera.fov

func _physics_process(delta):
	# part 1 robot movement (forward and backward)
	if abs(direction)>m_movement_start:
		velocity = (direction * SPEED * delta) * Vector3(sin(rotation.y),
						0 ,cos(rotation.y)) #trigonometry
	else: #we stop moving
		velocity = Vector3.ZERO
	
	var dir = Input.get_axis("backward","forward")
	# no key pressed -> stop
	if dir == 0 :
		direction*=friction
		has_stopped=true
		camera.fov = lerpf(camera.fov,based_cam_fov,delta*fov_change_speed)
	# key pressed -> move forward or backward
	else:
		direction+=acc_speed*dir
		apply_continuous_shake() #shake screen
		
		camera.fov = lerpf(camera.fov,max_cam_fov,delta*fov_change_speed)
		if (has_stopped): 
			apply_shake() #only apply it once
		has_stopped=false
	
	move_and_slide()
	
	# part 2 camera movement and rotation
	var camera_x = Input.get_axis("camera_u","camera_d")
	var camera_y = Input.get_axis("camera_r","camera_l")
	# we apply the rotation to the camera and player
	if (camera.rotation_degrees.x<max_angle_x and camera.rotation_degrees.x>-max_angle_x) or(camera.rotation_degrees.x>max_angle_x and camera_x>0) or (camera.rotation_degrees.x<-max_angle_x and camera_x<0):
		camera.rotate_x(CAM_SPEED*camera_x)
	rotate_y(CAM_SPEED*camera_y)
	
func _process(delta):
	move_cam_shake(delta) #shaking screen


# camera shake

func apply_shake() -> void:
	shake_strength_plus=randomStrength

func apply_continuous_shake() -> void:
	shake_strength=randomStrength*2

func random_offset() -> float:
	return float(rng.randf_range(-(shake_strength+shake_strength_plus), shake_strength+shake_strength_plus))
	
func move_cam_shake(delta):
	shake_strength = lerpf(shake_strength,0,shakeFade*delta)
	shake_strength_plus = lerpf(shake_strength_plus,0,shakeFade*delta)
	camera.h_offset = random_offset()
	camera.v_offset = random_offset()
