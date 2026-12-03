@icon("res://assets/icons/MdiDice.svg")
@abstract class_name RandomManager extends RefCounted

## Table containing numbers from 0 to [member RNG_TABLE_SIZE] - 1. 
static var RNG_TABLE : Array = []

## The index used by the [member RNG_TABLE]. Is increased every time an RNG call is made.
static var table_index : int = 0

## The seed used for shuffling the numbers in the [member RNG_TABLE]
static var rng_table_seed : int = 0

## THe number of elements that will exist in the [member RNG_TABLE]
const RNG_TABLE_SIZE : int = 1001

## Function that returns a number from the RNG table.
static func _get_number() -> int:
	
	# If the index is the same number as the number of elements in the table,
	# then reset the index.
	if table_index == RNG_TABLE.size():
		table_index = 0
		return RNG_TABLE[table_index]
	
	# Increases the the index for the RNG table by one.
	table_index += 1
	
	#print_rich("🎲[b] Returning Random Number: [/b]", RNG_TABLE[table_index], "[b] Index: [/b]", table_index)
	FightManager.update_ui_signal.emit()
	
	return RNG_TABLE[table_index]

## Returns a randomly chosen element of the [param input_array].
static func choose_random_element(input_array : Array) -> Variant:
	# Chooses a random integer that ranges from 0 to the size of the input array minus 1.
	var new_index : int = get_remapped_int(0, (input_array.size() - 1))
	return input_array[new_index]

## Returns a random float value remapped to the given [param min_value] and [param max_value]
static func get_remapped_float(min_value : float, max_value : float) -> float:
	return clampf(remap(_get_number(), RNG_TABLE.min(), RNG_TABLE.max(), min_value, max_value), min_value, max_value)

## Returns a random integer value remapped to the given [param min_value] and [param max_value]
static func get_remapped_int(min_value : int, max_value : int) -> int:
	@warning_ignore("narrowing_conversion")
	return clampi(roundi(remap(_get_number(), RNG_TABLE.min(), RNG_TABLE.max(), min_value, max_value)), min_value, max_value)


static func generate_seed() -> void:
	rng_table_seed = randi()

## Creates a basic ordered array, then shuffles it according to the [member rng_table_seed].
static func generate_new_rng_table() -> void:
	RNG_TABLE = range(RNG_TABLE_SIZE)
	seeded_shuffle(RNG_TABLE)
	return

## Shuffles the given array using the [member rng_table_seed].
static func seeded_shuffle(target_array : Array) -> void:
	
	# Creats a new RNG class used to shuffle the RNG table.
	var rng = RandomNumberGenerator.new()
	
	# Sets the seed for the RNG class to be the rng_table_seed.
	rng.seed = rng_table_seed
	
	# Fisher Yates shuffle algorithm: https://en.wikipedia.org/wiki/Fisher–Yates_shuffle
	
	# Basically goes from the last entry to the first.
	for i in range(target_array.size() -1, 0, -1):
		
		# The target location of the shuffled element
		var j = target_array[rng.randi_range(0, i)]
		
		# Stores the entry so that it can be swapped around properly.
		var temp_entry = target_array[i]
		
		
		# Swaps around the entries at index i and j.
		target_array[i] = target_array[j]
		
		target_array[j] = temp_entry
	
	print_rich("🎲[b] RNG Table: [/b]", target_array)
	
	print_rich("🎲[b] RNG Table Seed: [/b]", rng_table_seed)
	return
	
