class_name Item
extends Area2D

@onready var stableTimer = $StableTimer
@onready var despawnTimer = $DespawnTimer
@onready var flashTimer = $FlashTimer

@onready var sprite = $Sprite2D

@export var type: String = ""

@export var stable_time = 4 # (float, 2, 6, 0.5)
@export var despawn_time = 3 # (float, 2, 6, 0.5)

@export var flash_speed = 9 # (float, 4, 10, 0.5)
@export var min_flash_duration = 0.1 # (float, 0.1, 0.4)

var blink : bool = false
var timer_dividend = null


func _ready():
	sprite.material.set_shader_parameter("flash", false)
	stableTimer.start(stable_time)

func _on_StableTimer_timeout():
	despawnTimer.start(despawn_time)
	timer_dividend = despawnTimer
	flashTimer.start(timer_dividend.time_left / flash_speed)
	alternate_flash()

func _on_FlashTimer_timeout():
	var duration = max(min_flash_duration, timer_dividend.time_left / flash_speed)
	flashTimer.start(duration)
	alternate_flash()

func alternate_flash():
	var opposite_flash_state = not sprite.material.get_shader_parameter("flash")
	sprite.material.set_shader_parameter("flash", opposite_flash_state)


func _on_DespawnTimer_timeout():
	queue_free()
