@abstract class_name DemoFileManager extends RefCounted

## The file path where the demo file will be saved.
const OPTIMIZED_SAVE_PATH = "user://OptimizedRecording.json"

const READABLE_SAVE_PATH = "user://ReadableRecording.json"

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

## Stores all of the information of the fight into a dictionary that is then saved in the demo file.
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
	
	var readable_file : FileAccess = FileAccess.open(READABLE_SAVE_PATH, FileAccess.WRITE)
	
	# Converts the recorded input dictionary into a stringified JSON format.
	var full_data : Dictionary = {
		"fight_data" : DemoFileManager.fight_data,
		"input_data" : DemoVCR.input_dictionary,
	}
	
	var string_data : String = JSON.stringify(full_data.duplicate(), "\t")
	
	# Stores the input dictionary as a string in the JSON demo file.
	readable_file.store_string(string_data)
	
	# Closes the demo file
	readable_file.close()
	
	# Opens the demo file and sets it to write mode.
	var demo_file : FileAccess = FileAccess.open(OPTIMIZED_SAVE_PATH, FileAccess.WRITE)
	
	# Stores the input dictionary as a string in the JSON demo file.
	demo_file.store_string(Compressor.compress())
	
	print("\n",DemoVCR.input_dictionary)
	# Closes the demo file
	demo_file.close()

	return

	#print("Playing demo...")
	#var demo_data : Dictionary = DemoFileManager._load_demo()
	#
	#if demo_data.is_empty() == true:
		#printerr("No Demo file was found.")
		#return
	#
	#var fight_data : Dictionary = demo_data["fight_data"]
	#
	#RandomManager.rng_table_seed = fight_data["rng_table_seed"]
	#
	#SceneChanger.change_to_arena(load(fight_data["fighter"]), self, true)
	#FightManager.reset_everything()


static func _load_demo(calling_node : Node) -> void:
	#if status == DemoVCR.RECORD_STATUS_ENUM.PLAYBACK:
	print_rich("[b]📁 Demo File Manager: [/b]Loading Demo...")
	
	# Checks to see if the demo file even exists.
	if FileAccess.file_exists(OPTIMIZED_SAVE_PATH) == false:
		printerr("📁 Demo File Manager: No demo file exists.")
		return
	
	# Opens the demo file and sets it to read mode.
	var demo_file : FileAccess = FileAccess.open(OPTIMIZED_SAVE_PATH, FileAccess.READ)
	
	# Grabs the whole demo file as text/string
	var json_string : String = demo_file.get_as_text()
	
	
	# Closes the demo file
	demo_file.close()
	
	var json := JSON.new()
	
	# Parses the json string
	var parse_result := json.parse(json_string)
	
	# If there was an error parsing, then stop running the function.
	if parse_result != OK:
		printerr("📁 Demo File Manager: JSON PARSE ERROR")
		return
		
	print_rich("[b]📁 Demo File Manager: [/b]Successfully loaded demo file.")
	
	# Sets fight data dictionary as the fight data extracted from the demo file.
	fight_data = json.data["fight_data"]
	
	# Sets the RNG Table seed as the one extracted from the demo file.
	RandomManager.rng_table_seed = fight_data["rng_table_seed"]
	
	# Changes the scene to the arena scene using the fighter that was in the demo file.
	SceneChanger.change_to_arena(load(fight_data["fighter"]), calling_node, true)
	
	# Resets everything in the fight manager
	FightManager.reset_everything()
	
	# Sets DemoVCR to playback.
	DemoVCR.status = DemoVCR.RECORD_STATUS_ENUM.PLAYBACK
	
	# Set the input dictionary as the one extracted from the demo file.
	DemoVCR.input_dictionary = Compressor.extract(json.data["input_data"])
	
	return
