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

#---------------------------- SOUNDS ----------------------------------------
@export var motor_sound:AudioStreamPlayer3D
var pitch_strength:float = 0.4:
	set(value):
		pitch_strength = clamp(value,0.4,1.4)
var pitch_start_val

var max_angle_x:int = 75

var direction:float = 0:
	set(val): # makes sure that the value is not too high or too low
		direction = clampf(val,-1.0,1.0)
		
var based_cam_fov:float
var max_cam_fov:float = 110.0
var fov_change_speed:float = 2.0

var has_stopped:bool = true


# check if we can move the player
var can_move = true


func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	based_cam_fov = camera.fov
	pitch_start_val = pitch_strength

func _physics_process(delta):
	# part 1 robot movement (forward and backward)
	if abs(direction)>m_movement_start:
		velocity = (direction * SPEED * delta) * Vector3(sin(rotation.y),
						0 ,cos(rotation.y)) #trigonometry
		
		#sounds
		Run_motor()
		pitch_strength+=2*delta
	else: #we stop moving
		velocity = Vector3.ZERO
		
		#sounds
		pitch_strength = lerpf(pitch_strength, pitch_start_val, delta*6)
		if floor(pitch_strength*100)/100 == pitch_start_val:
			Stop_motor()
		else:
			Run_motor()
	
	var dir = Input.get_axis("backward","forward")
	# no key pressed -> stop
	if dir == 0 or can_move == false:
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
	
	if (can_move):
		var rot_dir = Input.get_axis("left","right")
		rotate_y(CAM_SPEED*-rot_dir)
		
		
	if (Input.is_action_just_pressed("shift")):
		can_move = false
	if (Input.is_action_just_released("shift")):
		can_move = true
	
	
#camera rotation with mouse
func _input(event: InputEvent) -> void:
	if Input.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			rotate_y(CAM_SPEED*-event.relative.x)
			if (camera.rotation_degrees.x<max_angle_x and camera.rotation_degrees.x>-max_angle_x) or(camera.rotation_degrees.x>max_angle_x and event.relative.y>0) or (camera.rotation_degrees.x<-max_angle_x and event.relative.y<0):
				camera.rotate_x(CAM_SPEED*event.relative.y)
	
func _process(delta):
	move_cam_shake(delta) #shaking screen
	
	


# camera shake

func apply_shake() -> void:
	shake_strength_plus=randomStrength

func apply_continuous_shake() -> void:
	shake_strength=randomStrength*1.7

func random_offset() -> float:
	return float(rng.randf_range(-(shake_strength+shake_strength_plus), shake_strength+shake_strength_plus))
	
func move_cam_shake(delta):
	shake_strength = lerpf(shake_strength,0,shakeFade*delta)
	shake_strength_plus = lerpf(shake_strength_plus,0,shakeFade*delta)
	camera.h_offset = random_offset()
	camera.v_offset = random_offset()

func Run_motor():
	if (motor_sound.playing==false):
		motor_sound.play()
	motor_sound.pitch_scale = pitch_strength
	
func Stop_motor():
	motor_sound.stop()
