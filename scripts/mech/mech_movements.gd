extends RigidBody3D

@export var speed: float = 6
@export var rot_speed: float = 1.2

@export var speaker_l : AudioStreamPlayer3D
@export var speaker_r : AudioStreamPlayer3D
var pitch_strength:float = 0.3:
	set(value):
		pitch_strength = clamp(value,0.3,0.8)
var pitch_start_val:float

var gravity: float = 3

var Z = Input.get_axis("mech_f","mech_b")
var rot_Y = Input.get_axis("mech_r","mech_l")

var can_move = false

func _ready() -> void:
	pitch_start_val = speaker_l.pitch_scale

func _physics_process(delta: float) -> void:
	Z = Input.get_axis("mech_f","mech_b")
	rot_Y = Input.get_axis("mech_r","mech_l")
	
	if (abs(Z)>0.2 or abs(rot_Y)>0.2) and can_move:
		#sounds
		Run_motor()
		pitch_strength +=2*delta
	else:
		pitch_strength = lerpf(pitch_strength, pitch_start_val, delta*6)
		if floor(pitch_strength*100)/100 == floor(pitch_start_val*100)/100:
			Stop_motor()
		else:
			Run_motor()
	
	if can_move:
		linear_velocity = Z*speed*get_global_transform().basis.z
		angular_velocity = Vector3(0, rot_Y*rot_speed,0)
	else: 
		linear_damp = 5.0
		



func Run_motor():
	if (speaker_l.playing==false):
		speaker_l.play()
	if (speaker_r.playing==false):
		speaker_r.play()
	speaker_l.pitch_scale = pitch_strength
	speaker_r.pitch_scale = pitch_strength
	
func Stop_motor():
	speaker_l.stop()
	speaker_r.stop()
