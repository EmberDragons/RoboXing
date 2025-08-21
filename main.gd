extends Node3D

enum State { ALLY, FIEND}

@export var our_state : State

signal test

func _ready():
	match our_state:
		State.ALLY:
			print('everything is fine')
		State.FIEND:
			print('shit')
			test.emit()
		_:
			print('messed up somewhere')



func _on_test() -> void:
	print('enemy indeed')
