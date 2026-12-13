@abstract class_name SettingsManager extends RefCounted
## In charge of both saving and loading settings into a persistent .cfg file.

## The file path where the demo file will be saved.
const SAVE_PATH = "user://settings.cfg"

## Dictionary that holds the values for the volume settings.
static var volume_settings : Dictionary[String, float] = {
	"master_volume" : 0.0,
	"music_volume" : 0.0,
	"sfx_volume" : 0.0,
}
## Dictionary that holds the input bindings for each action.
static var input_settings : Dictionary[StringName, Array] = {}

## Dictionary that holds the input bindings for each action.
static var display_settings : Dictionary[StringName, Variant] = {
	"vsync" : null,
	"max_fps" : null,
	"display_mode" : null,
}

static func save_settings() -> void:
	
	print("Saving Settings...")
	
	var config : ConfigFile = ConfigFile.new()
	
	_update_stored_settings()
	_update_stored_input_map()
	
	for volume in volume_settings.keys():
		config.set_value("Volume", volume, volume_settings[volume])
	
	for action in InputMap.get_actions():
		config.set_value("Input Mapping", action, input_settings[action])
	
	for setting in display_settings.keys():
		config.set_value("Display", setting, display_settings[setting])
	
	config.save(SAVE_PATH)

static func load_settings(calling_node : Node) -> void:
	
	input_settings.clear()
	
	var config : ConfigFile = ConfigFile.new()
	
	var load_result : Error = config.load(SAVE_PATH)
	
	if load_result != OK:
		printerr("Failed to load settings.cfg file.")
		match load_result:
			ERR_FILE_NOT_FOUND:
				printerr("No settings.cfg file exists; creating one...")
				save_settings()
				return
			ERR_CANT_OPEN:
				printerr("Can't open settings.cfg file.")
				return
			ERR_INVALID_DATA:
				printerr("settings.cfg has invalid data.")
				return
			ERR_FILE_CORRUPT:
				printerr("settings.cfg file is corrupt.")
				return
			#ERR_INVALID_DATA:
				#printerr()
				#return
			_:
				printerr("Unknown error")
				return
	
	# Grabs all of the values for the volume settings and then updates the volume_settings dictionary with those values.
	for volume in volume_settings.keys():
		volume_settings[volume] = config.get_value("Volume", volume)
		
	# Grabs all of the values for the input settings and then updates the input_settings dictionary with those values.
	for action in InputMap.get_actions():
		
		var retrieved_value = config.get_value("Input Mapping", action)
		
		# Checks if there's no data assigned to the action.
		if retrieved_value == null:
			printerr("Settings Manager: Action in InputMap doesn't have a value set in the cfg file. Giving it an empty array...")
			input_settings[action] = []
			continue
		
		input_settings[action] = retrieved_value
		
	# Grabs all of the values for the display settings and then updates the display_settings dictionary with those values.
	for setting in display_settings.keys():
		display_settings[setting] = config.get_value("Display", setting)
	
	print_rich("[b]Settings Manager: [/b]Successfully loaded settings file.")
	
	_apply_saved_settings()
	_apply_saved_input_map()
	
	calling_node.get_tree().call_group("InputRemapButton", "update_input_labels")
	
	return 


static func _update_stored_settings() -> void:
	volume_settings["master_volume"] = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))
	volume_settings["music_volume"] = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Music"))
	volume_settings["sfx_volume"] = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("SFX"))
	
	display_settings["vsync"] = DisplayServer.window_get_vsync_mode()
	display_settings["max_fps"] = Engine.max_fps
	display_settings["display_mode"] = DisplayServer.window_get_mode()

static func _update_stored_input_map() -> void:
	var input_map_dict : Dictionary[StringName, Array] = {}
	
	# Grabs all of the actions in the InputMap
	for action in InputMap.get_actions():
		
		# Adds an entry to the input_map_dict of each action and the events associated with the action.
		input_map_dict[StringName(action)] = InputMap.action_get_events(StringName(action))
	
	input_settings = input_map_dict

static func _apply_saved_input_map() -> void:
	
	for action in input_settings.keys():
		
		InputMap.action_erase_events(StringName(action))
		
		var input_event_array : Array[InputEvent] = input_settings[StringName(action)]
		
		for input_event in input_event_array:
			
			InputMap.action_add_event(StringName(action), input_event)
	
	return

## Applies of all the settings that were in the settings json file.
static func _apply_saved_settings() -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), volume_settings["master_volume"])
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), volume_settings["music_volume"])
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), volume_settings["sfx_volume"])
	
	DisplayServer.window_set_vsync_mode(display_settings["vsync"])
	Engine.max_fps = display_settings["max_fps"]
	DisplayServer.window_set_mode(display_settings["display_mode"])
