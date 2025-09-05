extends Node3D
#-----------------------------SWITCHING TO MECH MODE-------------------------
@export var MECH : RigidBody3D
@export var PLAYER : CharacterBody3D
@export var controller_pos : Node3D

@export var move_text : TextureRect
@export var ws_text :CompressedTexture2D
@export var awsd_text :CompressedTexture2D

@export var space_text : TextureRect

var is_in_range: bool = false
var is_inside: bool = false


func _process(delta: float) -> void:
	# set the mech controls:
	if(Input.is_action_just_pressed("space") and is_in_range):
		if (is_inside == false): #we go into mech mode
			is_inside = true
			PLAYER.can_move = false
			PLAYER.global_position = controller_pos.global_position
			
			MECH.can_move = true
			
			move_text.texture = awsd_text
		else: #we go into mech mode
			is_inside = false
			PLAYER.can_move = true
			PLAYER.position.x+= 0.05 #just so that it feels like he got off
			
			MECH.can_move = false
			
			move_text.texture = ws_text



func _on_area_3d_body_entered(body: Node3D) -> void:
	if body.is_in_group("player"):
		is_in_range = true
		space_text.visible = true


func _on_area_3d_body_exited(body: Node3D) -> void:
	if body.is_in_group("player"):
		is_in_range = false
		space_text.visible = false
