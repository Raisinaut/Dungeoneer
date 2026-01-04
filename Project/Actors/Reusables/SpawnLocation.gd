extends Area2D

var colliding_bodies : Array = []
var colliding_areas : Array = []


# Returns true if no bodies are within area
func is_clear() -> bool :
	if colliding_bodies.size() == 0 and colliding_areas.size() == 0:
		return true
	else:
		return false

# Track colliding bodies
func _on_SpawnLocation_body_entered(body):
	colliding_bodies.append(body)
func _on_SpawnLocation_body_exited(body):
	colliding_bodies.erase(body)


func _on_SpawnLocation_area_entered(area):
	colliding_areas.append(area)
func _on_SpawnLocation_area_exited(area):
	colliding_areas.erase(area)
