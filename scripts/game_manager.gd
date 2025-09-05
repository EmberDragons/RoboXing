extends Node3D

@export var bt_list : Array[StaticBody3D]
@export var win_screen : TextureRect
@export var GOAL_text : Label
@export var GOAL_tab : Control
@export var hit_sound : AudioStreamPlayer
@export var win_sound : AudioStreamPlayer


var count:int
var start_count:int

func _ready() -> void:
	for bt in bt_list:
		count+=1
	start_count = count

func _process(delta: float) -> void:
	if GOAL_text != null:
		GOAL_text.text = "Buttons left:  "+str(start_count-count)+" / " + str(start_count)
	if (Input.is_action_just_pressed("TAB")):
		GOAL_tab.visible = bool(1-float(GOAL_tab.visible))
		
	for bt in bt_list:
		if bt.can_change == false:
			bt_list.erase(bt)
			count-=1
			hit_sound.play()
	
	#win
	if count == 0:
		wait(1)

func wait(seconds: float) -> void:
	count = -1
	await get_tree().create_timer(seconds).timeout
	win_screen.visible = true
	win_sound.play()
