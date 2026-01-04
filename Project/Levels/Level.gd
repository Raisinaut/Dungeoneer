@tool
class_name Level
extends Node2D

signal generation_done
signal player_exited

@export var REFRESH_ALL := false #toggle to remake tilemap in tool script
@export var random_generation := true # if false, no checks will happen regarding size, path validity, or enemies
@export_range(12, 512) var map_width : int = 64 # The map width in tiles
@export_range(6, 512) var map_height : int = 42 # map height in tiles
@export var grid_square_size : int = 8 #the size of a grid square in pixels
@export_range(3, 512) var room_size_min : int = 3 #in tiles
@export_range(3, 512) var room_size_max : int = 16 #in tiles
@export var num_rooms : int = -1 # -1 to get average room amount per map size, otherwise any int
@export var min_rooms : int = 1
@export var max_spawners : int = 0 # the min # of spawners per room
@export_range(0.0, 1.0, 0.01) var spawner_chance : float = 0.5 # the chance of a chest spawning in a room
@export_range(1, 16) var spawner_ratio : int = 16 # per x tiles, 1 may be a spawner tile
@export_range(0.0, 1.0, 0.01) var spawner_enemy_ratio : float = .25 # the chance of hard enemies to spawn instead of easy ones
@export_range(0.0, 1.0, 0.01) var chest_chance : float = 0.25 # the chance of a chest spawning in a room
@export_range(0.0, 1.0, 0.01) var path_length : float = 0.5 #percentage controlling which rooms are chosen to be the start and end, according to possible shortest and longest path distances

@export_category("Scenes")
@export var Spawner : PackedScene = null
@export var HardEnemy : PackedScene = null
@export var EasyEnemy : PackedScene = null
@export var Treasure : PackedScene = null
@export var Entrance : PackedScene = null
@export var Exit : PackedScene = null
@export var ysort : Node2D

@onready var floorMap: TileMapLayer = $FloorMap
@onready var ceilingMap: TileMapLayer = $CeilingMap
@onready var floorColor: Sprite2D = $FloorColor
@onready var border1 := $Border
@onready var border2 := $Border2
@onready var border3 := $Border3
@onready var border4 := $Border4

class Room:
	var rect: Rect2 #position and size of the room by pixels
	var distance_ranking: float #for use by the pathfinding algorithm
	var spawners:Array #positions of spawners in rooms in pixels
	var treasures:Array #positions of treasures in rooms in pixels
	static func sort_ascending(a : Room, b : Room) -> bool:
		if a.distance_ranking < b.distance_ranking:
			return true
		return false


class LevelData:
	var rooms: Array = []
	var paths: Array = []
	var entrance: Vector2
	var exit: Vector2

@onready var currentLevel: LevelData = null
@onready var currentPlayer: Node = null


func _process(_delta):
	if Engine.is_editor_hint():
		if REFRESH_ALL:
			if random_generation:
				generate()
			else:
				pass
			move_player()
			set_border()
			REFRESH_ALL = false

func player_exit():
	emit_signal("player_exited")

func move_player():
	if ysort && currentPlayer:
		currentPlayer.position = currentLevel.entrance

func set_border():
	if currentLevel:
		border1.position = Vector2(map_width / 2, -1 / 2) * grid_square_size
		border1.get_child(0).shape.extents = Vector2((map_width + 2) * grid_square_size, grid_square_size) / 2
		border2.position = Vector2(map_width / 2, map_height + (1 / 2)) * grid_square_size
		border2.get_child(0).shape.extents = Vector2((map_width + 2) * grid_square_size, grid_square_size) / 2
		border3.position = Vector2(-1 / 2, map_height / 2) * grid_square_size
		border3.get_child(0).shape.extents = Vector2(grid_square_size, (map_height + 2) * grid_square_size) / 2
		border4.position = Vector2(map_width + (1 / 2), map_height / 2) * grid_square_size
		border4.get_child(0).shape.extents = Vector2(grid_square_size, (map_height + 2) * grid_square_size) / 2

func set_generation(_map_width, _map_height, _room_size_min, _room_size_max, _num_rooms, _min_rooms, _max_spawners, _spawner_chance, _spawner_ratio, _spawner_enemy_ratio, _chest_chance, _path_length):
	map_width = _map_width
	map_height = _map_height
	room_size_min = _room_size_min
	room_size_max = _room_size_max
	num_rooms = _num_rooms
	min_rooms = _min_rooms
	max_spawners = _max_spawners
	spawner_chance = _spawner_chance
	spawner_ratio = _spawner_ratio
	spawner_enemy_ratio = _spawner_enemy_ratio
	chest_chance = _chest_chance
	path_length = _path_length

func generate():
	floorMap.clear()
	ceilingMap.clear()
	
	currentPlayer = null
	if ysort:
		for child in ysort.get_children():
			if !child.is_in_group("Player"):
				child.queue_free()
			else:
				currentPlayer = child

	floorColor.region_rect.size = Vector2(map_width, map_height) * grid_square_size
	# fill entire map area with destrucible void tiles
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	for i in range(0, map_width):
		for j in range(0, map_height):
			floorMap.set_cell(Vector2i(i, j), 0, Vector2i(0,0)) ## change tile type here
			if (j == 0):
				floorMap.set_cell(Vector2i(i, j+map_height), 0, Vector2i(0,0))
			else:
				ceilingMap.set_cell(Vector2i(i, j), 0, Vector2i(0,0))
	
	currentLevel = generate_data(map_width, map_height, rng)
	for r in currentLevel.rooms:
		for x in range(r.rect.position.x, r.rect.end.x):
			for y in range(r.rect.position.y, r.rect.end.y):
				floorMap.set_cell(Vector2(x,y), -1) #clear cell
				ceilingMap.set_cell(Vector2(x,y), -1)
		if Treasure && ysort:
			for t in r.treasures:
				var treasure = Treasure.instantiate()
				treasure.position = (t * grid_square_size)
				ysort.call_deferred("add_child", treasure)
		if Spawner && ysort:
			for s in r.spawners:
				if s in r.treasures:
					continue
				var spawner = Spawner.instantiate()
				spawner.position = (s * grid_square_size)
				if (rng.randf_range(0.0, 1.0) <= spawner_enemy_ratio && !Engine.is_editor_hint()):
					spawner.set_Enemy_to_Spawn(HardEnemy)
				elif (!Engine.is_editor_hint()):
					spawner.set_Enemy_to_Spawn(EasyEnemy)
				ysort.call_deferred("add_child", spawner)
	for path in currentLevel.paths:
		for point in path:
			#clear cell
			floorMap.set_cell(point, -1)
			ceilingMap.set_cell(point, -1)
	
	if Entrance && ysort:
		var entrance = Entrance.instantiate()
		entrance.position = currentLevel.entrance
		ysort.call_deferred("add_child", entrance)
	
	if Exit && ysort:
		var exit = Exit.instantiate()
		exit.position = currentLevel.exit
		ysort.call_deferred("add_child", exit)
		exit.connect("player_detected", player_exit)
	set_border()
	emit_signal("generation_done")

func generate_data(width, height, rng) -> LevelData:
	var level_data = LevelData.new()
	level_data.rooms = generate_rooms(width, height, rng)
	level_data.paths = generate_paths(level_data.rooms, rng)
	
	#Entrance room was chosen at random in room generation phase
	level_data.entrance = (level_data.rooms.front().rect.position + Vector2(1,1)) * grid_square_size
	var exit_room_i = round((len(level_data.rooms) - 1) * path_length)
	level_data.exit = (((level_data.rooms[exit_room_i]).rect.position + (level_data.rooms[exit_room_i]).rect.end) / 2) * grid_square_size
	return level_data

func generate_rooms(width, height, random: RandomNumberGenerator) -> Array: #returns array of valid rooms
	var rooms:Array = []
	#Determines max number of rooms by dividing the total number of tiles by the average size room
	if num_rooms == -1:
		num_rooms = (width * height) / ((room_size_min + room_size_max) / 2 )
	
	var loop_protect = 0
	var room_count = 0
	var i = num_rooms
	while(i > 0):
		# Generate new room and check for intersection with others
		var new_room := get_random_room(random)
		if room_intersects(rooms, new_room):
			pass
		else:
			rooms.push_back(new_room)
			room_count += 1
		
		if room_count < min_rooms:
			if loop_protect > 100:
				break
			i += 1
			loop_protect += 1
		i -= 1
	rank_rooms(rooms, random)
	return rooms

func get_random_room(random: RandomNumberGenerator) -> Room:
	var new_room = Room.new()
	
	# Randomly chooses the dimensions of the room
	var width = random.randi_range(room_size_min, room_size_max);
	var height = random.randi_range(room_size_min, room_size_max);
	# Randomly chooses coordinate that will fit the chosen size room within the map + 1 tile
	var x = random.randi_range(grid_square_size, (map_width * grid_square_size) - (grid_square_size * (width + 1))) / grid_square_size;
	var y = random.randi_range(grid_square_size, (map_height * grid_square_size) - (grid_square_size * (height + 1))) / grid_square_size;
	new_room.rect = Rect2(x, y, width, height)
	
	# Randomly choose spawner and treaure distribution with maximum amount of room_size_min
	# Add spawner positions
	var num_spawners = 0
	var spawner_chance_met : bool = random.randf() <= spawner_chance
	var blah = (((width - 1) * (height - 1)) - num_spawners) / spawner_ratio
	while (num_spawners < max_spawners && spawner_chance_met && num_spawners < blah):
		num_spawners += 1
		var spawn_pos_x = random.randi_range(x+1, x + width - 2)
		var spawn_pos_y = random.randi_range(y+1, y + height - 3)
		var spawner_position = Vector2(spawn_pos_x, spawn_pos_y)
		if spawner_position in new_room.spawners:
			num_spawners -= 1
			continue
		new_room.spawners.append(spawner_position)
	# Add treasure positions
	var num_treasures = 0
	var chest_chance_met : bool = random.randf() <= chest_chance
	while (chest_chance_met && num_treasures < 1):
		num_treasures += 1
		new_room.treasures.append(Vector2(random.randi_range(x+2, x + width - 2), random.randi_range(y+2, y + height - 3)))
	
	return new_room

func rank_rooms(rooms:Array, random:RandomNumberGenerator):
	var start = random.randi_range(0, len(rooms) - 1)
	rooms[start].distance_ranking = 0
	var start_room = rooms.pop_at(start)
	var start_room_center = (start_room.rect.position + start_room.rect.end) / 2
	for r in rooms:
		var r_center = (r.rect.position + r.rect.end) / 2
		var vector: Vector2 = r_center - start_room_center
		r.distance_ranking = sqrt((pow(vector.x, 2.0) + pow(vector.y, 2.0)))
	rooms.sort_custom(Room.sort_ascending)
	rooms.push_front(start_room)

func room_intersects(rooms: Array, new_room: Room) -> bool:
	for r in rooms:
		if new_room.rect.intersects(r.rect):
			return true
	return false

func generate_paths(rooms: Array, random: RandomNumberGenerator) -> Array:
	var paths: Array = []
	
	var r0 = rooms[0]
	for i in range(1, len(rooms)):
		var r1 = rooms[i]
		var r0_center = (r0.rect.position + r0.rect.end) / 2
		var r1_center = (r1.rect.position + r1.rect.end) / 2
		
		# 0 is horizontal, 1 is vertical
		if (random.randi_range(0,1) == 1):
			paths.push_back(get_line(r0_center.x, r1_center.x, r0_center.y, Vector2.AXIS_X))
			paths.push_back(get_line(r0_center.y, r1_center.y, r1_center.x, Vector2.AXIS_Y))
		else:
			paths.push_back(get_line(r0_center.y, r1_center.y, r0_center.x, Vector2.AXIS_Y))
			paths.push_back(get_line(r0_center.x, r1_center.x, r1_center.y, Vector2.AXIS_X))
		r0 = r1
	return paths

func get_line(start: int, end: int, constant: int, axis: int) -> Array:
	var points: Array = []
	for t in range(min(start, end), max(start, end) + 1):
		var point := Vector2.ZERO
		var point2 := Vector2.ZERO
		var point3 := Vector2.ZERO
		match axis:
			Vector2.AXIS_X: 
				point = Vector2(t, constant)
				point2 = Vector2(t, constant - 1)
				point3 = Vector2(t, constant + 1)
			Vector2.AXIS_Y: 
				point = Vector2(constant, t)
				point2 = Vector2(constant - 1, t)
				point3 = Vector2(constant + 1, t)
		points.push_back(point)
		points.push_back(point2)
		points.push_back(point3)
	return points

func delete_tile(world_position : Vector2):
	var local_position = floorMap.to_local(world_position)
	var map_position = floorMap.local_to_map(local_position)

	floorMap.set_cell(map_position, -1)
	ceilingMap.set_cell(map_position, -1)
