extends StaticBody2D

signal player_detected

@onready var levelDown = $LevelDown


func _ready():
	PlayerStats.stairs_position = self.global_position

func _on_PlayerDetection_body_entered(body):
	if body.name == "Player":
		print("Going down...")
		
		# Pause game until audio is finished playing
		get_tree().paused = true
		AudioManager.play_stream(levelDown)
		await AudioManager.audio_finished
		get_tree().paused = false
		
		emit_signal("player_detected")
		PlayerStats.level += 1
		# go to next level scene


func _on_ClearDetection_body_entered(body):
	if body.is_in_group("Spawner") || body.is_in_group("Chest"):
		body.queue_free()
