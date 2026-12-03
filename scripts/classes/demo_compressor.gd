@icon("res://assets/icons/LucideShrink.svg")

@abstract class_name Compressor extends RefCounted
## Class responsible for compressing demo files to save on file size and extracting the info for it to be readable by [DemoVCR].


enum DEMO_OUTPUT_TYPE {
	## Records a demo file and saves it in a format that is readable for humans but is not optimized for file size.
	READABLE,
	
	## Records a demo file and saves it in a format that is optimized for file size but is unreadable for humans.
	OPTIMIZED,
	
	BOTH,
}

## Regular expression pattern used for 
const REGEX_PATTERN : String = r'(?<key>"[^"]+"|[A-Za-z0-9+\/]+)(?<value>"(?:\\.|[^"])*"|[^,}\[]|\[[^\]]*\])'

## List of all the names of the actions/inputs a player can perform and their abreviations.
const ACTION_NAMES : Dictionary = {
	"left" : "!",
	"right" : "@",
	"up" : "#",
	"down" : "$",
	"star_punch" : "%",
	"block" : "^",
	"block_lower" : "*",
	"block_upper" : "(",
	"left_punch" : ")",
	"right_punch" : "-",
}

static func compress() -> String:
	
	var input_dict := {}
	
	# Converts all of the int tick entries to base 64.
	for key in DemoVCR.input_dictionary.keys():
	
		var base64_key = BaseConverter.int_to_base64(key)
		input_dict[base64_key] = shorten_action_names(DemoVCR.input_dictionary[key])
	
	# Converts the input dictionary into a string without quotation marks, colons and curly brackets.
	var string_input_dictionary = str(input_dict).remove_chars(':",{}')
	var regex = RegEx.new()
	regex.compile("\\s+")
	
	# Removes the whitespaces from string_input_dictionary using regular expression.
	var optimized_input_dictionary : String = regex.sub(string_input_dictionary, "", true)
	
	# Converts the recorded input dictionary into a stringified JSON format.
	var full_data : Dictionary = {
		"fight_data" : DemoFileManager.fight_data,
		"input_data" : optimized_input_dictionary,
	}
	
	var input_data : String = JSON.stringify(full_data.duplicate(), "")
	
	# Removes quotation marks one more time just in case.
	input_data.replace('"', "")
	
	return input_data


static func extract(input_string : String) -> Dictionary:
	
	# Removes the curly brackets used for dictionaries
	input_string.trim_prefix("{").trim_suffix("}")
	
	# Dark Voodoo magic that seperates the ticks from the inputs.
	var regex = RegEx.create_from_string(REGEX_PATTERN)
	
	# Black dictionary which will be used to store/reformat the keys and value seperated from the input string.
	var input_data : Dictionary = {}

	# Uses the Regular Expression to seperate the ticks,
	# assigned to the group named "key", and the actions performed on that tick,
	# assigned to the group named "value"
	for result in regex.search_all(input_string):
		
		# If the string starts with "[", it means it's an array.
		if result.get_string("value").begins_with("[") == true:
			
			# Grabs the characters that are in the array, removes the square brackets [],
			# then splits each character to form an actual Array[String] not a String that is representing an array.
			var reformatted_string : Array = result.get_string("value").remove_chars("[],").split()
			input_data[result.get_string("key")] = reformatted_string
			continue
		
		# If the string does NOT starts with "[", it means it's just a single string character.
		input_data[result.get_string("key")] = result.get_string("value")
	
	var int_dict := {}
	
	# Basically, takes each tick value and converts it from Base 64 back to an integer value.
	for key in input_data:
		var int_key := BaseConverter.base64_to_int(key)
		int_dict[int_key] = lengthen_action_names(input_data[key])
		
	
	return int_dict

## Helper function that converts the inputs in the array from the normal action names, to shorter abreviated ones in order to save file size.
static func shorten_action_names(actions : Variant) -> Variant:
	# Checks for single string entries.
	if actions is String:
		actions = ACTION_NAMES[actions]
		return actions
	
	# Checks for multiple input entries.
	elif actions is Array:
		for i in range(actions.size()):
			# Reformats the actions to be the shortened action names.
			actions[i] = ACTION_NAMES[actions[i]]
		return actions
		
	printerr("shorten_action_names(): Action is neither an Array or a string.")
	return actions

## Helper function that converts the inputs in the array from shorter abreviated names the normal action names in order to properly play them back.
static func lengthen_action_names(actions : Variant) -> Variant:
	
	# Checks for single string entries.
	if actions is String:
		actions = ACTION_NAMES.find_key(actions)
		return actions
		
	# Checks for multiple input entries.
	elif actions is Array:
		for i in range(actions.size()):
			
			# Reformats the actions to be the shortened action names.
			actions[i] = ACTION_NAMES.find_key(str(actions[i]))
		return actions
		
	printerr("lengthen_action_names(): Action is neither an Array or a string.")
	return actions
