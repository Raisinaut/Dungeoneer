extends CanvasLayer

@onready var bestLevel = $TextureRect/BestLevel
@onready var bestCoins = $TextureRect/BestCoins
@onready var startButton = $TextureRect/StartButton

@export var level_scene: PackedScene

func _ready():
	sync_stats()
	startButton.grab_focus()

func sync_stats():
	bestLevel.text = str(PlayerStats.deepest_level)
	bestCoins.text = str(PlayerStats.most_coins_collected)


func _on_StartButton_pressed():
	GameManager.goto_scene("Game")
