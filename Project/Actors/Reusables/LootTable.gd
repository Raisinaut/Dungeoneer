@tool
extends Node

@export var items : Array[PackedScene] : set = set_items
@export var chances : Array[float] : set = set_chances

func drop_item(spawn_pos : Vector2, parent : Node):
	var item = get_single_item()
	if item:
		var item_inst = item.instantiate()
		item_inst.global_position = spawn_pos
		parent.call_deferred("add_child", item_inst)


# Returns a single item scene based on it's corresponding chance value
# Note that rarer drops have higher precedent
func get_single_item() -> PackedScene:
	
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	var item : PackedScene = null
	var roll = rng.randf()
	for c in sorted_copy(chances):
		if roll >= 1.0 - c:
			var index = chances.find(c, 0) # get actual index
			item = items[index] # use found index to return corresponding item
			break
	return item


# Returns a sorted copy (ascending order) of the input array
# Does not modify the input array
func sorted_copy(array : Array) -> Array:
	var copy := array.duplicate()
	copy.sort()
	return copy



################################
##### Editor Hint Behavior #####
################################

# Adapt chance array size to match item array size
func set_items(new_array):
	items = new_array
	_sync_array_size(items, chances)
	notify_property_list_changed()

# Helps to fix out of sync arrays
func set_chances(new_array):
	chances = new_array
	if len(chances) != len(items):
		_sync_array_size(items, chances)

func _sync_array_size(array1 : Array, array2 : Array):
	if len(array1) > len(array2):
		while len(array1) > len(array2):
			array2.push_back(0.0)
	elif len(array1) < len(array2):
		while len(array1) < len(array2):
			array2.pop_back()
