extends Sprite2D

@export var flash_interval = 0.1 # (float, 0.05, 0.4, 0.05)

@onready var interval = $Interval
@onready var totalDuration = $TotalDuration
var opposite_flash_state : bool


func _ready():
	material.set_shader_parameter("flash", false)


func _on_Interval_timeout():
	_alternate_flash()

func _on_TotalDuration_timeout():
	material.set_shader_parameter("flash", false)
	interval.stop()


func _alternate_flash():
	opposite_flash_state = not material.get_shader_parameter("flash")
	material.set_shader_parameter("flash", opposite_flash_state)


####################
# EXTERNAL FUNCTIONS
####################
func flash_for(duration : float):
	material.set_shader_parameter("flash", true)
	totalDuration.start(duration)
	interval.start(flash_interval)
