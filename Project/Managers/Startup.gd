extends Node

@export var desktop_res: Vector2 = Vector2(840, 480)
@export var mobile_res: Vector2 = Vector2(720, 1280)


var mobile_platforms = ["Android", "iOS" ]


func _ready():
	# Load mobile
	if mobile_platforms.has(OS.get_name()):
		#set_game_resolution(mobile_res.x, mobile_res.y)
#		OS.set_window_fullscreen(true)
		GameManager.goto_scene("Mobile")
	# Load Desktop
	else:
		#set_game_resolution(desktop_res.x, desktop_res.y)
		GameManager.goto_scene("Game")


func set_game_resolution(width : int, height : int):
	ProjectSettings.set_setting("display/window/size/viewport_width", width)
	ProjectSettings.set_setting("display/window/size/viewport_height", height)
	get_window().set_size(Vector2(width, height))
