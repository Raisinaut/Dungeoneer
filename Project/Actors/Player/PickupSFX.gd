extends AudioStreamPlayer

@export var health: AudioStream
@export var bomb: AudioStream
@export var coin: AudioStream


func set_pickup_stream(item : String):
	
	match (item):
		"Health":
			stream = health
		"Bomb":
			stream = bomb
		"Coin":
			stream = coin
