class_name Bomb
extends Item

@export var detonation_time = 2.5 # (float, 1, 5, 0.1)
@export var detonation_duration = 0.1 # (float, 0.05, 0.3, 0.05)

@onready var detonationTimer = $DetonationTimer
@onready var hitBoxTimer = $HitBoxTimer
@onready var hitBox = $HitBox
@onready var tileDetection = $TileDetection
@onready var tileDetectionShape = $TileDetection/CollisionShape2D
@onready var groundHighlight = $GroundHighlight
@onready var detonate = $Detonate

var active : bool = false # determines if player can pickup


func _ready():
	groundHighlight.hide()
	hitBox.deactivate()
	tileDetection.deactivate()
	if active == true:
		begin_detonation()


func begin_detonation():
	# Indicators
	groundHighlight.show()
	sprite.material.set_shader_parameter("flash", false)
	# Halt despawn timers
	despawnTimer.stop()
	stableTimer.stop()
	# Start detonation timers
	timer_dividend = detonationTimer
	detonationTimer.start(detonation_time)
	flashTimer.start(timer_dividend.time_left / flash_speed)


# Activate hitbox for a duration
func _on_DetonationTimer_timeout():
	# Sound
	AudioManager.play_stream(detonate, 2)
	# Indicators
	groundHighlight.hide()
	sprite.material.set_shader_parameter("flash", true)
	# FX Timers
	flashTimer.stop()
	# Interaction
	hitBoxTimer.start(detonation_duration)
	hitBox.activate()
	tileDetection.activate()
	
# Free object after duration
func _on_HitBoxTimer_timeout():
	queue_free()


# Unique interactions
func _on_HitBox_area_entered(area):
	if area != self:
		print(self.name + " affecting " + area.name)
		
		if area.is_in_group("Item"):
			# Set off other bombs
			if area is Bomb:
				area.begin_detonation()
			else:
				area.queue_free()
		# Destroy Chests
#		elif area.is_in_group("Chest"):
#			area.queue_free()
		

# If tile is detected, delete it from tilemap
func _on_TileDetection_body_entered(body):
	if body.is_in_group("Tile"):
		var level : Level = body.get_parent()
		var center = tileDetection.global_position
		var pixel_range = tileDetectionShape.shape.extents.x - 1
		# tell the level to clear all tiles in range of this position
		for x in range (-pixel_range, pixel_range):
			for y in range (-pixel_range, pixel_range):
				var delete_position = center + Vector2(x, y)
				level.delete_tile(delete_position)

func detonation_timer_active() -> bool:
	return detonationTimer.time_left == detonation_time
