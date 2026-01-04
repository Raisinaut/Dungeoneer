extends Control

var current_selection = null

func _ready():
	setup_neighbours()
	connect_button_focuses()


func _process(_delta):
	if current_selection:
		if Input.is_action_just_pressed("ui_left"):
			var neighbour = get_node(current_selection.focus_neighbor_left)
			if neighbour:
				neighbour.grab_focus()
			else:
				current_selection.grab_focus()
		elif Input.is_action_just_pressed("ui_right"):
			var neighbour = get_node(current_selection.focus_neighbor_right)
			if neighbour:
				neighbour.grab_focus()
			else:
				current_selection.grab_focus()
		elif Input.is_action_just_pressed("ui_select"):
			press_current_button()
		elif Input:
			current_selection.grab_focus()


func press_current_button():
	current_selection.activate()


# Sets proper neighbours for each button
func setup_neighbours():
	var options : Array = get_children()
	var num_options = len(options)

	# first
	options[0].focus_neighbor_right = options[1].get_path()

	# middle
	for i in range(1, num_options-1):
		options[i].focus_neighbor_left = options[i-1].get_path()
		options[i].focus_neighbor_right = options[i+1].get_path()

	# last
	options[num_options-1].focus_neighbor_left = options[num_options-2].get_path()


func update_selection(button : Node):
	current_selection = button

func connect_button_focuses():
	for btn in get_children():
		if btn is Button:
			btn.connect("focus_entered", Callable(self, "update_selection").bind(btn))
