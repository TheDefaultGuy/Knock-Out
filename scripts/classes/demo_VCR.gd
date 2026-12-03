@icon("res://assets/icons/BxsVideoRecording.svg")
class_name DemoVCR extends Node
## Class responsible for recording player inputs to create a demo file and playing back player inputs from a Demo file.

## Enum that stores the modes for demo recording/playback.
enum RECORD_STATUS_ENUM {
	
	## Means that it's currently recording a demo.
	RECORDING,
	
	## Means that it's currently playing a demo.
	PLAYBACK,
	
	## Means that it's not playing a demo, but also isn't recording either.
	NEITHER,
}

## List of all the names of the actions/inputs a player can perform and their abreviations.
const ACTION_NAMES : Dictionary[String, String] = {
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

## Device ID assigned to inputs simulated by this class.
static var SIMULATED_DEVICE_ID : int = -32

## Stores whether it's recording a demo, or playing back a demo.
static var status : RECORD_STATUS_ENUM = RECORD_STATUS_ENUM.RECORDING

## Variable that stores the current process loop or "tick".
## Basically works as a timestamp for when an input was performed.
static var tick : int = 0

## Dictionary that stores all of the recorded inputs and the [member tick] when it happened.
## The key are the ticks and the values are arrays that hold all of the inputs that were either held or released at that tick.
static var input_dictionary : Dictionary = {}

## The index that keeps track of which entry of the [member input_dictionary] is currently being checked.
## This is done to avoid having to check the whole dictionary to see if the current tick is even IN the dictionary.
var dictionary_index : int = 0

## Array that stores all of the inputs that are currently being held.
var input_array : Array[String] = []

## Dictionary used to store and reference the pressed status of each action in [member ACTION_NAMES].
var action_pressed_status : Dictionary[String, bool] = {
	"left" : false,
	"right" : false,
	"up" : false,
	"down" : false,
	"star_punch" : false,
	"block" : false,
	"block_lower" : false,
	"block_upper" : false,
	"left_punch" : false,
	"right_punch" : false,
}

## Dictionary used to store and reference the pressed status of each action in [member ACTION_NAMES].
var stored_action_pressed_status : Dictionary[String, bool] = {}


func _ready() -> void:
	
	# Resets these values just in case.
	tick = 0
	dictionary_index = 0
	input_dictionary = {}
	
	stored_action_pressed_status = action_pressed_status.duplicate()
	
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Global.pause_game_signal.connect(handle_pause)
	
	
	if status == DemoVCR.RECORD_STATUS_ENUM.PLAYBACK:
		
		# Loads the demo file and grabs the data extracted by the demo file.
		var demo_data : Dictionary = DemoFileManager._load_demo()
		
		input_dictionary = demo_data["input_data"]
		return


func _physics_process(_delta: float) -> void:
	replay_inputs()
	
	# Increases the tick by one for every loop.
	tick += 1

func _exit_tree() -> void:
	# Don't save a demo if it was NOT set to record.
	if status != RECORD_STATUS_ENUM.RECORDING:
		return
	
	# Save the demo when the fight is over or game is closed.
	DemoFileManager._save_demo(self)

func _input(_event: InputEvent) -> void:
	
	# Don't run the function if it's NOT set to record.
	if status != RECORD_STATUS_ENUM.RECORDING:
		return
		
	#if Input.is_action_just_pressed("save"):
		#
		#print(input_dictionary)
		#DemoFileManager._save_demo(self)
		#return
	
	# Resets input_array to be empty
	input_array = []
	
	# Iterates through every action in the ACTION_NAMES
	for action in ACTION_NAMES.keys():
		
		# If that action was either pressed or release during that tick,
		# then it gets recorded and added to the input_dictionary
		if Input.is_action_just_pressed(action):
			action_pressed_status[action] = true
			
		elif Input.is_action_just_released(action):
			action_pressed_status[action] = false
	check_new_inputs()
	add_inputs_to_dictionary()

## Checks which inputs have changed and adds the ones that have to the [member input_array]
func check_new_inputs() -> void:
	for action in action_pressed_status.keys():
		
		# If an action is currently being pressed that previously wasn't, then add it to the input_array.
		if action_pressed_status[action] != stored_action_pressed_status[action]:
			input_array.append(action)
			
			# Updates stored_action_pressed_status so that it knows the input has been accounted for.
			stored_action_pressed_status[action] = action_pressed_status[action]

## Function that handles recording inputs when the game gets paused.
func handle_pause() -> void:
	
	print("Demo Recorder: Pause toggled at tick: ", tick)
	
	# Resets input_array to be empty
	input_array = []

	
	# If the action_pressed_status dictionary is NOT empty,
	# Then check the pressed status of every action and compare it to the value stored in the action_pressed_status dictionary.
	for action in ACTION_NAMES.keys():
		
		# If there is a vlue that doesn't match the current action pressed status,
		# then record it in the input_dictionary, since it was an input that happened during the pause.
		action_pressed_status[action] = false

	print("Demo Recorder: handle_pause(): Inputs changed during pause: ", input_array)
	
	check_new_inputs()
	add_inputs_to_dictionary()


## Helper function that adds the inputs that are in the [member input_array]
## as entries in the [member input_dictionary] along with the [member tick] it occured.
func add_inputs_to_dictionary() -> void:
	
	# If no input was recorded, then don't add any entry to the input_dictionary.
	if input_array.is_empty() == true:
		return
	
	# If only one input happend, store it as itself and not as a single entry in an array.
	# This is done to save file size on super unnecessary [] brackets for single entry arrays .
	if input_array.size() == 1:
		input_dictionary[tick] = input_array[0]
		
		#print("add_inputs_to_dictionary() Single Input: ", input_array[0], " @ tick: ", tick)
		return
		
	# Adds the input to the input dictionary with the tick it happened as the key.
	input_dictionary[tick] = input_array
	return

## Function that reads the entries in the [member input_dictionary] and simulates player inputs using the entries.
func replay_inputs() -> void:
	
	# Don't run the function if it's currently NOT set to play back a demo.
	if status != RECORD_STATUS_ENUM.PLAYBACK:
		return
	
	# Don't run the function if there are no entries in the input dictionary.
	if input_dictionary.is_empty() == true:
		printerr("Demo Recorder: No Entries in input dictionary.")
		return
		
	
	if dictionary_index == input_dictionary.keys().size():
		push_warning("Demo Recorder: End of the Demo; no more inputs.")
		return
	
	var tick_entry = (input_dictionary.keys()[dictionary_index])
	
	# Checks if the current tick matches with the current tick stored in the input dictionary.
	if tick == tick_entry:
		
		if input_dictionary[tick] is String:
			simulate_input(input_dictionary[tick])
			
		elif input_dictionary[tick] is Array:
			for input in input_dictionary[tick]:
				simulate_input(input)
			
		# Increases the index by one if the current tick WAS stored in the input dictionary.
		dictionary_index += 1


#region Helper functions

## Takes the given [param input] and simulates the input event.
func simulate_input(input : String) -> void:
	var event = InputEventAction.new()
			
	# Sets the action of the even as the input registered in the input dictionary.
	event.action = input
	
	# Sets the pressed status of the input event as the opposite of what it currently is.
	# Basically toggles inputs on and off.
	event.pressed = !Input.is_action_pressed(input)
	
	# Setting the input's device as negative because it's not a physical input device performing the input.
	event.device = SIMULATED_DEVICE_ID
	
	if event.pressed == true:
		print("Demo Recorder: Pressing Input: ", input)
	Input.parse_input_event(event)
	return
#endregion
