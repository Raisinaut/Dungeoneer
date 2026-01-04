extends Button

@export var scene_to_load: String = ""

func _on_MenuButton_button_up():
	activate()


func activate():
	if scene_to_load:
		var ok = GameManager.goto_scene(scene_to_load)
#		print(ok)
	else:
		print("Could not load. No " + self.name + " scene provided.")
