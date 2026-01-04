extends StaticBody2D

@onready var ySort = get_parent()

@onready var spawnManager = $SpawnManager
@onready var sprite = $AnimatedSprite2D
@onready var openSound = $OpenSound
@onready var lootTable = $LootTable

var opened : bool = false
var loot : Array = []


# Open chest when player is close
func _on_Detection_body_entered(body):
	if not opened and body.name == "Player":
		open()
	elif body.is_in_group("Spawner"):
		body.queue_free()

func open():
	sprite.play("Open")
	AudioManager.play_stream(openSound)
#	generate_loot()
	var spawn_array = spawnManager.get_all_empty_locations()
	for pos in spawn_array:
		instance_item(lootTable.get_single_item(), pos)
	opened = true

# Place item near chest in unoccupied space
func instance_item(item : PackedScene, pos : Vector2):
	var spawn_location = pos
	
	if item and spawn_location:
		var item_inst = item.instantiate()
		item_inst.global_position = spawn_location
		ySort.call_deferred("add_child", item_inst)
