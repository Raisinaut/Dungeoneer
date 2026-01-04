extends Node

const scenes = {
	"Title": "res://Interface/Title.tscn",
	"Game": "res://LevelTestEnvironment.tscn",
	"Mobile": "res://Interface/Mobile/Phone.tscn"
}

var current_scene = null
var player = null

func _ready():
	#find the current scene
	var root = get_tree().get_root()
	current_scene = root.get_child(root.get_child_count() - 1)

func goto_scene(scene_name): #changes the scene safely. use the scene name in 'scenes' instead of typing a path: "goto_scene("Title")
	call_deferred("_deferred_goto_scene", scenes[scene_name])

func _deferred_goto_scene(path, root : Node = get_tree().get_root()):
	var s = load(path).instantiate()
	
	root.add_child(s)
	get_tree().set_current_scene(s)
	current_scene.queue_free()
	current_scene = s
