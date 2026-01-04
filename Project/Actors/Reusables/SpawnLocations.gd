extends Node2D

# This node manages the array of locations controlled by the spawner


func get_random_empty_location():
	var open_locations = get_all_empty_locations()
	
	if open_locations.size() > 0:
		var rand_loc = open_locations[randi() % open_locations.size()]
		return rand_loc
	else:
		return null

func get_all_empty_locations() -> Array:
	var open_locations : Array = []
	
	for n in get_children():
		if n.is_clear():
			open_locations.append(n.global_position)
	
	return open_locations
