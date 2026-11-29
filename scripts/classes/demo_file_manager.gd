@abstract class_name DemoFileManager extends RefCounted

## The file path where the demo file will be saved.
const SAVE_PATH = "user://DemoRecording.json"

## Dictionary where data regarding the fight is stored.
static var fight_data : Dictionary = {
	"fighter" : null,
	"time" : null,
	"points" : null,
	"result" : null,
	"date" : null,
	"last_tick" : null,
	"rng_table_seed" : null,
}

static func _save_fight_data(calling_node : Node) -> void:
	fight_data.clear()
	fight_data["fighter"] = calling_node.owner.enemy_scene.resource_path
	fight_data["time"] = TimeKeeper.delta_time
	fight_data["points"] = PointsManager.points
	fight_data["result"] = Global.winner
	fight_data["date"] = Time.get_datetime_string_from_system()
	fight_data["last_tick"] = DemoVCR.tick
	fight_data["rng_table_seed"] = RandomManager.rng_table_seed

## Saves the recorded inputs as a JSON file.
static func _save_demo(calling_node : Node) -> void:
	
	print_rich("[b]📁 Demo File Manager: [/b]Saving Demo...")
	
	_save_fight_data(calling_node)
	
	# Opens the demo file and sets it to write mode.
	var demo_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	
	# Converts the recorded input dictionary into a stringified JSON format.
	var full_data : Dictionary = {
		"fight_data" : fight_data,
		"input_data" : DemoVCR.input_dictionary,
	}
	
	var input_data = JSON.stringify(full_data.duplicate(), "")
	
	#input_data.replace('"', "")
	print(input_data)
	
	# Stores the input dictionary as a string in the JSON demo file.
	demo_file.store_string(input_data)
	
	# Closes the demo file
	demo_file.close()
	return

static func _load_demo() -> Dictionary:
	
	print_rich("[b]📁 Demo File Manager: [/b]Loading Demo...")
	
	# Checks to see if the demo file even exists.
	if FileAccess.file_exists(SAVE_PATH) == false:
		printerr("📁 Demo File Manager: No demo file exists.")
		return {}
	
	# Opens the demo file and sets it to read mode.
	var demo_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	
	# Grabs the whole demo file as text/string
	var json_string := demo_file.get_as_text()
	
	# Closes the demo file
	demo_file.close()
	
	var json := JSON.new()
	
	# Parses the json string
	var parse_result := json.parse(json_string)
	
	# If there was an error parsing, then stop running the function.
	if parse_result != OK:
		printerr("📁 Demo File Manager: JSON PARSE ERROR")
		return {}
		
	print_rich("[b]📁 Demo File Manager: [/b]Successfully loaded demo file.")
	
	# Grabs the input data saved in the JSON demo file.
	var input_data : Dictionary = json.data["input_data"]
	
	var retyped_input_data : Dictionary[int, Variant] = {}
	
	# Retypes all of the keys retreived from the JSON file to be integers instead of string.
	# Then set the input_dictionary to be the retrieved inputs from the JSON demo file.
	for key in input_data.keys():
		
		#print(key)
		retyped_input_data[int(key)] = input_data[key]
	
	var new_dict : Dictionary = {}
	
	new_dict["fight_data"] = json.data["fight_data"]
	new_dict["input_data"] = retyped_input_data
	
	return new_dict
