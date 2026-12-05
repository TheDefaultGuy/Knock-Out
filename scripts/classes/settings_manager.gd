@abstract class_name SettingsManager extends RefCounted

## The file path where the demo file will be saved.
const SAVE_PATH = "user://settings.json"

static var settings_values : Dictionary = {
	"master_volume" : 0.0,
	"music_volume" : 0.0,
	"sfx_volume" : 0.0,
}

static func save_settings() -> void:
	
	var settings_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	
	_update_stored_settings()
	
	var string_data : String = JSON.stringify(settings_values.duplicate(), "\t")
	
	# Stores the settings_values dictionary as a string in the JSON demo file.
	settings_file.store_string(string_data)
	
	# Closes the settings file
	settings_file.close()

static func load_settings() -> void:
	
	var settings_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	
	# Grabs the whole demo file as text/string
	var json_string : String = settings_file.get_as_text()
	
	# Closes the settings file
	settings_file.close()
	
	var json : JSON = JSON.new()
	
	# Parses the json string
	var parse_result : Error = json.parse(json_string)
	
	# If there was an error parsing, then stop running the function.
	if parse_result != OK:
		printerr("Settings Manager: JSON PARSE ERROR")
		return 
		
	print_rich("[b]Settings Manager: [/b]Successfully loaded settings file.")
	
	# Updates the settings value dictionary to match the values that were stored in the json file.
	settings_values = json.data

	_apply_saved_settings()

static func _update_stored_settings() -> void:
	settings_values["master_volume"] = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))
	settings_values["music_volume"] = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Music"))
	settings_values["sfx_volume"] = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("SFX"))

## Applies of all the settings that were in the settings json file.
static func _apply_saved_settings() -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), settings_values["master_volume"])
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), settings_values["music_volume"])
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), settings_values["sfx_volume"])
