extends Node2D

@onready var level = $Level
@onready var interface = $Interface


class Difficulty:
	var map_width: Array = [] # [min, max, steps, curve, value]
	var map_height: Array = [] # steps is amt of total steps desired from min to max
	var room_min: Array = [] # curve is a float https://raw.githubusercontent.com/godotengine/godot-docs/3.4/img/ease_cheatsheet.png (ask me!!)
	var room_max: Array = []
	var num_rooms: Array = []
	var min_rooms: Array = []
	var max_spawners: Array = []
	var spawner_chance: Array = []
	var spawner_ratio: Array = []
	var hard_enemy_chance: Array = []
	var chest_chance: Array = []
	var path_length_percent: Array = []
	#set the value by stepping and then return value associated with the specified curve
	static func step_apply_curve(arr):
		var val = remap(arr[4], arr[0], arr[1], 0.0, 1.0)
		arr[4] = clamp(remap(val + (1.0/arr[2]), 0.0, 1.0, arr[0], arr[1]), arr[0], arr[1])
		var eased = remap(ease(val, arr[3]), 0.0, 1.0, arr[0], arr[1])
		arr[5] = eased ### just for testing
		return eased
	func reset_values():
		map_width[4] = map_width[0]
		map_height[4] = map_height[0]
		room_min[4] = room_min[0]
		room_max[4] = room_max[0]
		num_rooms[4] = num_rooms[0]
		min_rooms[4] = min_rooms[0]
		max_spawners[4] = max_spawners[0]
		spawner_chance[4] = spawner_chance[0]
		spawner_ratio[4] = spawner_ratio[0]
		hard_enemy_chance[4] = hard_enemy_chance[0]
		chest_chance[4] = chest_chance[0] 
		path_length_percent[4] = path_length_percent[0]
	func print_all(): #for testing
		print("map_width ", map_width[5])
		print("map_height ", map_height[5])
		print("room_min ", room_min[5])
		print("room_max ", room_max[5])
		print("num_rooms ", num_rooms[5])
		print("min_rooms ", min_rooms[5])
		print("max_spawners ", max_spawners[5])
		print("spawner_chance ", spawner_chance[5])
		print("spawner_ratio ", spawner_ratio[5])
		print("hard_enemy_chance ", hard_enemy_chance[5])
		print("chest_chance ", chest_chance[5])
		print("path_length_percent ", path_length_percent[5])
	
var difficulty: Difficulty = null

# Called when the node enters the scene tree for the first time.
func _ready():
	difficulty = Difficulty.new()
	# my aim is for about 20 floors deep to be max difficulty
	difficulty.map_width = 			[10, 32, 20, 1, 16, 0] #ignore index 5, the zeroes. they are for printing
	difficulty.map_height = 			[12, 24, 20, 1, 12, 0]
	difficulty.room_min = 			[6, 4, -20, 1, 4, 0]
	difficulty.room_max = 			[8, 4, -20, 1, 4, 0]
	difficulty.num_rooms = 			[1, 10, 20, .8, 1, 0]
	difficulty.min_rooms = 			[2, 6, 5, 3, 1, 0]
	difficulty.max_spawners = 		[1, 3, 20, 1, 1, 0]
	difficulty.spawner_chance =	 	[0.3, 1.0, 20, .2, 0.25, 0]
	difficulty.spawner_ratio = 		[10, 6, 20, .4, 4, 0]
	difficulty.hard_enemy_chance = 	[.05, .7, 20, 1.6, .05, 0]
	difficulty.chest_chance = 		[.4, .2, -20, 2, .5, 0]
	difficulty.path_length_percent= 	[.9, 1.0, 20, 1, .5, 0]
	
	level.player_exited.connect(_on_Level_player_exited)
	interface.game_over.connect(_on_Interface_game_over)
	interface.reset.connect(_on_Interface_reset)
	
	_on_Level_player_exited()

func _on_Level_player_exited():
	level.set_generation(
		round(Difficulty.step_apply_curve(difficulty.map_width)), 
		round(Difficulty.step_apply_curve(difficulty.map_height)), 
		round(Difficulty.step_apply_curve(difficulty.room_min)), 
		round(Difficulty.step_apply_curve(difficulty.room_max)), 
		round(Difficulty.step_apply_curve(difficulty.num_rooms)), 
		round(Difficulty.step_apply_curve(difficulty.min_rooms)), 
		round(Difficulty.step_apply_curve(difficulty.max_spawners)), 
		Difficulty.step_apply_curve(difficulty.spawner_chance), 
		round(Difficulty.step_apply_curve(difficulty.spawner_ratio)), 
		Difficulty.step_apply_curve(difficulty.hard_enemy_chance), 
		Difficulty.step_apply_curve(difficulty.chest_chance), 
		Difficulty.step_apply_curve(difficulty.path_length_percent)
		)
	level.generate()
	difficulty.print_all()
	GameManager.player.global_position = level.currentLevel.entrance


func _on_Interface_game_over():
	pass

func _on_Interface_reset():
	difficulty.reset_values()
	level.set_generation(
		round(Difficulty.step_apply_curve(difficulty.map_width)), 
		round(Difficulty.step_apply_curve(difficulty.map_height)), 
		round(Difficulty.step_apply_curve(difficulty.room_min)), 
		round(Difficulty.step_apply_curve(difficulty.room_max)), 
		round(Difficulty.step_apply_curve(difficulty.num_rooms)), 
		round(Difficulty.step_apply_curve(difficulty.min_rooms)),
		round(Difficulty.step_apply_curve(difficulty.max_spawners)), 
		Difficulty.step_apply_curve(difficulty.spawner_chance), 
		round(Difficulty.step_apply_curve(difficulty.spawner_ratio)), 
		Difficulty.step_apply_curve(difficulty.hard_enemy_chance), 
		Difficulty.step_apply_curve(difficulty.chest_chance), 
		Difficulty.step_apply_curve(difficulty.path_length_percent)
		)
	difficulty.print_all()
	level.generate()
	GameManager.player.global_position = level.currentLevel.entrance
	GameManager.player.spawn()
