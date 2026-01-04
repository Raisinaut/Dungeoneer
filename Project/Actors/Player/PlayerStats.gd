extends Node

@export var starting_health = 4
@export var starting_bombs = 2
@export var max_health: int = 9
@export var max_bombs: int = 9
@export var max_coins: int = 9999

@export var coin_value: int = 5

@onready var health = starting_health: set = set_health
@onready var bombs = 0: set = set_bombs
@onready var level = 0: set = set_level
@onready var coins = 0: set = set_coins
@onready var stairs_distance = Vector2.ZERO: set = update_stairs_distance

var stairs_position : Vector2

# HIGH SCORE TRACKERS
var deepest_level = 0
var most_coins_collected = 0
var score: int = 0
var high_score:int = 0

signal no_health
signal health_changed(value)
signal bombs_changed(value)
signal coins_changed(value)
signal level_changed(value)
signal stairs_distance_changed(value)


func _ready():
	reset_values()


# SETTERS ----------------------------------------------------------------------
func set_health(value):
	health = clamp(value, 0, max_health)
	emit_signal("health_changed", health)
	if health <= 0:
		emit_signal("no_health")

func set_bombs(value):
	bombs = clamp(value, 0, max_bombs)
	emit_signal("bombs_changed", bombs)

func set_coins(value):
	coins = clamp(value, 0, max_coins)
	emit_signal("coins_changed", coins)

func set_level(value):
#	print("Level " + str(value))
	level = value
	emit_signal("level_changed", level)


# UPDATE FUNCTIONS -------------------------------------------------------------
func update_stairs_distance(player_position : Vector2):
	var divisor = 8 # pixels per unit of distance
	if stairs_position && player_position:
		stairs_distance = int(player_position.distance_to(stairs_position) / divisor)
		var direction_to_stairs = player_position.direction_to(stairs_position).round()
		direction_to_stairs = use_largest_XY(direction_to_stairs)
		emit_signal("stairs_distance_changed", stairs_distance, direction_to_stairs)

func update_high_score():
	if level > deepest_level:
		deepest_level = level
	if coins > most_coins_collected:
		most_coins_collected = coins
	score = level * max(1, coins)
	high_score = deepest_level * max(1, most_coins_collected)


# UTILITY ----------------------------------------------------------------------
func reset_values():
	level = 1
	coins = 0
	health = starting_health
	bombs = starting_bombs
	emit_signal("health_changed", health)
	emit_signal("bombs_changed", bombs)
	emit_signal("coins_changed", coins)
	emit_signal("level_changed", level)

# Ignores lesser axis of input Vector
func use_largest_XY(v : Vector2) -> Vector2:
	if abs(v.x) >= abs(v.y):
		v.y = 0
	else:
		v.x = 0
	return v
