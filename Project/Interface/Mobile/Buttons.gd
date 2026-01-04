extends Control

@onready var ui = $UI
@onready var move = $Move
@onready var action = $Action


func _ready():
	# Sync phone buttons with input actions
	connect_buttons(ui, "ui_")
	connect_buttons(move, "move_")
	connect_buttons(action, "")


func connect_buttons(node_group : Node, prefix : String):
	for button in node_group.get_children():
		var action_name = prefix + button.name.to_lower()
		
		button.connect("button_down", Callable(self, "virtual_press").bind(action_name))
		button.connect("button_up", Callable(self, "virtual_release").bind(action_name))


func virtual_press(action_name : String):
	var a = InputEventAction.new()
	a.action = action_name
	a.button_pressed = true
	Input.parse_input_event(a)


func virtual_release(action_name : String):
	var a = InputEventAction.new()
	a.action = action_name
	a.button_pressed = false
	Input.parse_input_event(a)

