@icon("res://assets/icons/BxsVideoRecording.svg")
class_name DemoVCR extends Node
## Class responsible for recording player inputs to create a demo file and playing back player inputs from a Demo file.

## Enum that stores the modes for demo recording/playback.
enum RECORD_STATUS_ENUM{
	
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

const ALPHABET : String = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/"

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

var start_handled : bool = false

func _ready() -> void:
	tick = 0
	dictionary_index = 0
	process_mode = Node.PROCESS_MODE_PAUSABLE
	Global.pause_game_signal.connect(handle_pause)
	start_handled = false
	
	if status == DemoVCR.RECORD_STATUS_ENUM.PLAYBACK:
		
		var demo_data : Dictionary = DemoFileManager._load_demo()
		
		#var retyped_demo_data : Dictionary[String, Variant] = {}
		#
		#
		#retyped_demo_data.assign(demo_data)
		
		input_dictionary = demo_data["input_data"]
		
		print(input_dictionary)
		return
	
	handle_start()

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
	
	#print("input")
	# Don't run the function if it's NOT set to record.
	if status != RECORD_STATUS_ENUM.RECORDING:
		return
	if Input.is_action_just_pressed("save"):
		DemoFileManager._save_demo(self)
	
	# Resets input_array to be empty
	input_array = []
	
	# Iterates through every action in the ACTION_NAMES
	for action in ACTION_NAMES.keys():
		
		# If that action was either pressed or release during that tick,
		# then it gets recorded and added to the input_dictionary
		if Input.is_action_just_pressed(action) or Input.is_action_just_released(action):
			
			action_pressed_status[action] = Input.is_action_pressed(action)
			input_array.append(action)
	
	add_inputs_to_dictionary()


## Function that handles recording inputs when the game gets paused.
func handle_pause() -> void:
	
	print("Demo Recorder: Pause toggled at tick: ", tick)
	
	# Resets input_array to be empty
	input_array = []
	
	# If the action_pressed_status dictionary is empty,
	# Then fill it with every action in ACTION_NAMES as the keys and their pressed status as the value.
	if action_pressed_status.is_empty() == true:
		
		print("Action Pressed Status is Empty.")
		
		#for action in ACTION_NAMES.keys():
			#action_pressed_status[action] = Input.is_action_pressed(action)
			#continue
		#print(action_pressed_status)
	
	# If the action_pressed_status dictionary is NOT empty,
	# Then check the pressed status of every action and compare it to the value stored in the action_pressed_status dictionary.
	for action in ACTION_NAMES.keys():
		
		# If there is a vlue that doesn't match the current action pressed status,
		# then record it in the input_dictionary, since it was an input that happened during the pause.
		if action_pressed_status[action] != Input.is_action_pressed(action):
			#if Input.is_action_pressed(action) == true:
				#continue
			input_array.append(action)
			action_pressed_status[action] = !action_pressed_status[action]
	
	print("Demo Recorder: handle_pause(): Inputs changed during pause: ", input_array)
	
	add_inputs_to_dictionary()

## Mainly used to record any unrecorded inputs at the very start (Tick 0).
func handle_start() -> void:
	
	print("Demo Recorder: Fight Started at tick: ", tick)
	
	# Resets input_array to be empty
	input_array = []
	
	# If the action_pressed_status dictionary is NOT empty,
	# Then check the pressed status of every action and compare it to the value stored in the action_pressed_status dictionary.
	for action in ACTION_NAMES.keys():
		#print(ACTION_NAMES.keys())
		#print(input_array)
		
		# Don't record any of the dodge inputs cause they mess stuff up.
		if action in ["left", "right", "down"]:
			continue
		
		# If there is a vlue that doesn't match the current action pressed status,
		# then record it in the input_dictionary, since it was an input that happened during the pause.
		if Input.is_action_pressed(action) == true:
			input_array.append(action)
		#continue
	
	print("Inputs held at the start: ", input_array)
	print(Input.is_action_pressed("up"))
	add_inputs_to_dictionary()


func int_to_base64(num: int) -> String:
	if num == 0:
		return "0"
	var result := ""
	while num > 0:
		result = ALPHABET[num % 64] + result
		num /= 64
	return result

func base64_to_int(number: String) -> int:
	var result = 0
	var power = 0

	# Convert from right to left
	for digit in number.to_lower().reverse():
		var value
		
		# Handle alphanumeric digits
		if digit.is_valid_int():
			value = digit.to_int()
		else:
			# Convert a-z to 10-35
			value = ord(digit) - ord("a") + 10
			
		if value >= 64:
			push_error("Invalid digit for given base")
			return 0
			
		result += value * pow(64, power)
		power += 1
		
	return result


## Helper function that adds the inputs that are in the [member input_array]
## as entries in the [member input_dictionary] along with the [member tick] it occured.
func add_inputs_to_dictionary() -> void:
	
	#    print(action_pressed_status)
	
	# If no input was recorded, then don't add any entry to the input_dictionary.
	if input_array.is_empty() == true:
		return
	
	# Converts the current tick from a decimal number to base 64 to optimize file size.
	var hex_tick : String = int_to_base64(tick)
	
	#print("Recording Inputs: ", input_array, " @ Tick: ", tick)
	
	input_array = shorten_action_names(input_array)
	
	# If only one input happend, store it as itself and not as a single entry in an array.
	# This is done to save file size on super unnecessary [] brackets for single entry arrays .
	if input_array.size() == 1:
		input_dictionary[hex_tick] = input_array[0]
		
		#print("add_inputs_to_dictionary() Single Input: ", input_array[0], " @ tick: ", tick)
		return
		
	# Adds the input to the input dictionary with the tick it happened as the key.
	input_dictionary[hex_tick] = input_array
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
	
	var tick_entry = base64_to_int(str(input_dictionary.keys()[dictionary_index]))
	
	# Checks if the current tick matches with the current tick stored in the input dictionary.
	if tick == tick_entry:
		
		# Converts the inputs stored from abreviations to the full action names so that they can properly be simulated.
		var reformatted_inputs = lengthen_action_names(input_dictionary[int_to_base64(tick)])
		
		if reformatted_inputs is String:
			simulate_input(reformatted_inputs)
			
		elif reformatted_inputs is Array:
			for input in reformatted_inputs:
				simulate_input(input)
			
		# Increases the index by one if the current tick WAS stored in the input dictionary.
		dictionary_index += 1


#region Helper functions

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

## Helper function that converts the inputs in the array from the normal action names, to shorter abreviated ones in order to save file size.
func shorten_action_names(actions : Variant) -> Variant:
	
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
func lengthen_action_names(actions : Variant) -> Variant:
	
	# Checks for single string entries.
	if actions is String:
		actions = ACTION_NAMES.find_key(actions)
		return actions
		
	# Checks for multiple input entries.
	elif actions is Array:
		for i in range(actions.size()):
			
			# Reformats the actions to be the shortened action names.
			actions[i] = ACTION_NAMES.find_key(actions[i])
		return actions
		
	printerr("lengthen_action_names(): Action is neither an Array or a string.")
	return actions
#endregion
	
