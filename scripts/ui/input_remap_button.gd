class_name InputRemapButton extends Button
## Ripped from Mostly Mad Productions https://www.youtube.com/watch?v=of9O44xr0Go

var action : StringName

var action_event_index : int = 0

const MNK_EVENT_INDEX : int = 0
const CONTROLLER_EVENT_INDEX : int = 1

const CONTROLLER_LABELS: Dictionary = {
	JoyButton.JOY_BUTTON_A: "A",
	JoyButton.JOY_BUTTON_B: "B",
	JoyButton.JOY_BUTTON_X: "X",
	JoyButton.JOY_BUTTON_Y: "Y",
	JoyButton.JOY_BUTTON_LEFT_SHOULDER: "LB",
	JoyButton.JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JoyButton.JOY_BUTTON_LEFT_STICK: "L3",
	JoyButton.JOY_BUTTON_RIGHT_STICK: "R3",
	JoyButton.JOY_BUTTON_DPAD_UP: "↑",
	JoyButton.JOY_BUTTON_DPAD_DOWN: "↓",
	JoyButton.JOY_BUTTON_DPAD_LEFT: "←",
	JoyButton.JOY_BUTTON_DPAD_RIGHT: "→",
	JoyButton.JOY_BUTTON_START: "Start",
	JoyButton.JOY_BUTTON_GUIDE: "Select"
}

const MOUSE_LABELS: Dictionary = {
	MouseButton.MOUSE_BUTTON_LEFT: "Mouse 1",
	MouseButton.MOUSE_BUTTON_RIGHT: "Mouse 2",
	MouseButton.MOUSE_BUTTON_MIDDLE: "Mouse 3",
	MouseButton.MOUSE_BUTTON_XBUTTON1: "Mouse 4",
	MouseButton.MOUSE_BUTTON_XBUTTON2: "Mouse 5",
	MouseButton.MOUSE_BUTTON_WHEEL_UP: "MWheel Up",
	MouseButton.MOUSE_BUTTON_WHEEL_DOWN: "MWheel Down",
}

func _ready() -> void:
	toggle_mode = true
	#_toggled(false)

func _toggled(toggled_on: bool) -> void:
	
	
	# Don't run the function if the action hasn't been set OR if an action with that name doesn't exist in the InputMap.
	if action.is_empty() == true or InputMap.has_action(StringName(action)) == false:
		print("EMPTY: ", action)
		return
	
	if toggled_on == true:
		text = "Press Key..."
		disabled = true
		#mouse_filter = Control.MOUSE_FILTER_PASS
		return
		
	if action_event_index >= InputMap.action_get_events(action).size():
		text = "Unassigned"
		return
		
	
	var input_event : InputEvent = InputMap.action_get_events(action)[action_event_index]
	
	change_label(input_event)

func change_label(input_event : InputEvent) -> void:
	
	print("change_label: ", input_event)
	
	match input_event:
	
	# Checks if the input event was a controller button press.
		_ when input_event is InputEventJoypadButton:
			if CONTROLLER_LABELS.has(input_event.button_index) == true:
				text = CONTROLLER_LABELS[input_event.button_index]
			else:
				text = "Button " + str(input_event.button_index)
		
		# Checks if the input event was a keyboard key press.
		_ when input_event is InputEventKey:
			if input_event.physical_keycode != 0:
				text = OS.get_keycode_string(input_event.physical_keycode)
			else:
				text = OS.get_keycode_string(input_event.keycode)
		
		# Checks if the input event was a mouse button press.
		_ when input_event is InputEventMouseButton:
			
			text = MOUSE_LABELS[input_event.button_index]
			#match input_event.button_index:
				#MouseButton.MOUSE_BUTTON_LEFT:
					#text = MOUSE_LABELS[MouseButton.MOUSE_BUTTON_LEFT]
					#
				#MouseButton.MOUSE_BUTTON_RIGHT:
					#text = MOUSE_LABELS[MouseButton.MOUSE_BUTTON_RIGHT]
					#
				#MouseButton.MOUSE_BUTTON_MIDDLE:
					#text = MOUSE_LABELS[MouseButton.MOUSE_BUTTON_MIDDLE]
					#
				#MouseButton.MOUSE_BUTTON_XBUTTON1:
					#text = MOUSE_LABELS[MouseButton.MOUSE_BUTTON_XBUTTON1]
					#
				#MouseButton.MOUSE_BUTTON_XBUTTON2:
					#text = MOUSE_LABELS[MouseButton.MOUSE_BUTTON_XBUTTON2]
				#_:
					#text = "ERROR"
	return

func _input(event: InputEvent) -> void:
	
	# Don't run the function if the action doesn't exist in the input map
	# or if the button isn't pressed.
	if InputMap.has_action(action) == false or is_pressed() == false:
		return
	
	# Check if the button has been pressed and if the event was either a Key or a Controller button.
	if event.is_pressed() and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton):
		
		if event is InputEventMouseButton or event is InputEventKey:
			action_event_index = MNK_EVENT_INDEX
			print("MNK press")
			
		elif event is InputEventJoypadButton:
			action_event_index = CONTROLLER_EVENT_INDEX
			print("Controller press")
		var action_events_list = InputMap.action_get_events(action)
		
		if action_event_index < action_events_list.size():
			InputMap.action_erase_event(action, action_events_list[action_event_index])
		
		InputMap.action_add_event(action, event)
		
		#action_event_index = InputMap.action_get_events(action).size() - 1
		button_pressed = false
		disabled = false
		#mouse_filter = Control.MOUSE_FILTER_STOP
		release_focus()
		return

func update_input_labels() -> void:
	var input_event_array : Array[InputEvent] = InputMap.action_get_events(action)
	if input_event_array.is_empty() == true:
		return
	change_label(input_event_array[MNK_EVENT_INDEX])
	print(input_event_array[MNK_EVENT_INDEX])
