class_name Compressor extends RefCounted


func compress(fight_data: Dictionary, dictionary : Dictionary) -> String:
	
	# Converts the input dictionary into a string without quotation marks
	var string_input_dictionary = str(DemoVCR.input_dictionary).remove_chars(':",')
	
	var regex = RegEx.new()
	regex.compile("\\s+")
	
	# Removes the whitespaces from string_input_dictionary
	var optimized_input_dictionary : String = regex.sub(string_input_dictionary, "", true)
	
	# Converts the recorded input dictionary into a stringified JSON format.
	var full_data : Dictionary = {
		"fight_data" : fight_data,
		"input_data" : optimized_input_dictionary,
	}
	
	var input_data : String = JSON.stringify(full_data.duplicate(), "")
	
	input_data.replace('"', "")
	
	return input_data
