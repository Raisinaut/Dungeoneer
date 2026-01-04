extends Control

@export var datetime_toggle: bool = false


@onready var options = $VBoxContainer/HBoxContainer/ScrollContainer/Options
@onready var scrollBar = $VBoxContainer/HBoxContainer/ScrollBar
@onready var scrollIndicator = $VBoxContainer/HBoxContainer/ScrollBar/ScrollIndicator
@onready var dateTime = $VBoxContainer/DateTime

const MAX_OPTIONS : int = 3


func _ready():
	options.get_child(0).grab_focus()
	update_indicator(0)
	for o in options.get_children():
		var _connected = o.connect("focus_entered", Callable(self, "update_indicator").bind(o.get_index()))


func update_indicator(option_index : int):
	var num_options = options.get_child_count()
	
	if num_options > 0:
		var bar_height = scrollBar.size.y
		var indicator_height = scrollIndicator.size.y
		
		var max_y = bar_height - indicator_height
		
		var increment = ceil(max_y / (num_options - 1))
		
		scrollIndicator.position.y = min(max_y, increment * option_index)
#		print("Position: " + str(scrollIndicator.rect_position.y))
		

func _process(_delta):
	update_datetime()
	

func update_datetime():
	var OS_datetime = Time.get_datetime_dict_from_system()
	
	var year : int = OS_datetime.year
	var month : int = OS_datetime.month
	var day : int = OS_datetime.day
	var hour : int = OS_datetime.hour
	var minute : int = OS_datetime.minute
	
	if datetime_toggle == false:
		# show time
		dateTime.text = str(hour) + ":" + int_to_fixed_digit_string(minute, 2)
	else:
		# show date
		dateTime.text = str(month) + "-" + str(day) + "-" + str(year)[-2] + str(year)[-1]


func int_to_fixed_digit_string(val : int, cap : int) -> String:
	var str_val = str(val)
	for _i in range(len(str_val), cap):
		str_val = str_val.insert(0, str(0))
	return str_val
