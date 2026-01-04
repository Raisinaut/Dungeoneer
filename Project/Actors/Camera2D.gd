extends Camera2D

@export var border_compensation = 6 # (int, 0, 6)
@export var follow_player: bool = false

@onready var player : Node = get_tree().get_root().find_child("Player")

var target : Node = null


func _ready():
	if follow_player == true:
		if player:
			target = player
		else:
			print("Camera3D did not find Player.")
	
	position.y -= border_compensation
