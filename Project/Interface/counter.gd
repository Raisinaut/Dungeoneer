@tool
extends HBoxContainer

const MAX_DIGITS = 5

@onready var count_label = $Count
@onready var icon = $CenterContainer/Icon

@export var digit_count : int = 2 : set = set_digit_count
@export var prepend : String = "" : set = set_prepend

func set_count(value : int) -> void:
	count_label.text = int_to_fixed_digit_string(value, digit_count)
	count_label.text = count_label.text.insert(0, prepend)

func int_to_fixed_digit_string(val : int, cap : int) -> String:
	var str_val = str(val)
	for _i in range(len(str_val), cap):
		str_val = str_val.insert(0, str(0))
	return str_val

func set_digit_count(value : int) -> void:
	value = clamp(value, 1, MAX_DIGITS)
	digit_count = value
	$Count.text = "0000".left(digit_count)

func set_prepend(value : String) -> void:
	prepend = value
	set_digit_count(digit_count)
	$Count.text = $Count.text.insert(0, prepend)
