extends PanelContainer

signal game_over

@onready var healthCounter = %Health
@onready var bombCounter = %Bombs
@onready var coinCounter = %Coins
@onready var stairsDistance = %StairsDistance
@onready var compass = %Compass
@onready var level = %Level

var connected : bool

func _ready():
	connected = PlayerStats.connect("health_changed", Callable(self, "set_health"))
	connected = PlayerStats.connect("bombs_changed", Callable(self, "set_bombs"))
	connected = PlayerStats.connect("level_changed", Callable(self, "set_level"))
	connected = PlayerStats.connect("coins_changed", Callable(self, "set_coins"))
	connected = PlayerStats.connect("stairs_distance_changed", Callable(self, "set_stairs_distance"))
	connected = PlayerStats.connect("no_health", Callable(self, "health_depleted"))
	
	set_health(PlayerStats.health)
	set_bombs(PlayerStats.bombs)


func set_health(value):
	healthCounter.set_count(value)
	
func set_bombs(value):
	bombCounter.set_count(value)
	
func set_coins(value):
	coinCounter.set_count(value)

func set_stairs_distance(dist : int, direction : Vector2):
	dist = round(clamp(dist, 0, 99))
	stairsDistance.set_count(dist)
	compass.match_direction(direction)

func set_level(value):
	level.set_count(value)

func health_depleted():
	emit_signal("game_over")
