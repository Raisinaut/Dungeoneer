extends Node

# Plays audio monophonically

@onready var ASP = $AudioStreamPlayer2D
#onready var player = PlayerStats.player

var highest_priority : int = 0
signal audio_finished


func play_stream(audio_node : Node, priority : int = 0):

	# Error check
	if not audio_node is AudioStreamPlayer2D and not audio_node is AudioStreamPlayer:
		print("AudioManager could not process " + audio_node.name)
		return
	
	# Allow more important sounds to continue
	if priority < highest_priority:
#		print("Cannot override priority sound.")
		return
	else:
		highest_priority = priority
	
	ASP.stop()
	
	# 2D audio specifics
	if audio_node is AudioStreamPlayer2D:
		ASP.max_distance = audio_node.max_distance + 100
		ASP.attenuation = audio_node.attenuation
		ASP.global_position = audio_node.global_position
	else:
		reset_ASP_values()
	
	ASP.volume_db = audio_node.volume_db
	ASP.stream = audio_node.stream
	
	ASP.play()



func _on_AudioStreamPlayer_finished():
	highest_priority = 0
	emit_signal("audio_finished")

func reset_ASP_values():
	ASP.max_distance = 1000
	ASP.attenuation = 0.0001
