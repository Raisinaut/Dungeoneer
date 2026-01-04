extends AnimatedSprite2D

@export var blink_time = 0.2 # (float, 0.05, 0.3, 0.05)

@onready var blinkTimer = $BlinkTimer


func _ready():
	material.set_shader_parameter("flash", false)

func _on_BlinkTimer_timeout():
	material.set_shader_parameter("flash", false)

####################
# EXTERNAL FUNCTIONS
####################
func blink():
	material.set_shader_parameter("flash", true)
	blinkTimer.start(blink_time)
