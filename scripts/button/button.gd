extends StaticBody3D

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var min_speed: float = 0.15

var can_change=true

func _on_area_3d_body_entered(body: Node3D) -> void:
	if can_change:
		if (body.name != "ButtonCol"):
			animation_player.play("down")
		if (body.is_in_group("rb_hit") and body.speed>=min_speed):
			animation_player.play("fall")
			can_change=false


func _on_area_3d_body_exited(body: Node3D) -> void:
	if can_change:
		if (body.name != "ButtonCol"):
			animation_player.play("up")
