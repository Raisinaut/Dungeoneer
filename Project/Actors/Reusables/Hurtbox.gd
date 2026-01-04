extends Area2D

signal incoming_damage

@export var Has_I_Frames := false
@export var invincibility_duration = 0.5 # (float, 0.1, 1.5, 0.1)

@onready var invincibilityTimer = $InvincibilityTimer
@onready var damageSound = $DamageSound

var invincible = false: set = set_invincible


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func set_invincible(value:bool):
	invincible = value
	if invincible == true:
		deactivate_collision()
	else:
		activate_collision()

func start_invincibility(duration):
	self.invincible = true
	invincibilityTimer.start(duration)

func stop_invincibility():
	invincibilityTimer.stop()
	self.invincible = false

func _on_InvincibilityTimer_timeout():
	self.invincible = false

func deactivate_collision():
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)
func activate_collision():
	set_deferred("monitoring", true)
	set_deferred("monitorable", true)


func _on_area_entered(area):
	var audio_priority = 0
	if get_parent().is_in_group("Player"):
		audio_priority = 3
	AudioManager.play_stream(damageSound, audio_priority)
	
	if Has_I_Frames == true:
		start_invincibility(invincibility_duration)
	if area.damage:
		emit_signal("incoming_damage", area.damage)
