extends Area2D

@export var damage = 1


func deactivate():
	set_deferred("monitorable", false)
	set_deferred("monitoring", false)
func activate():
	set_deferred("monitorable", true)
	set_deferred("monitoring", true)
