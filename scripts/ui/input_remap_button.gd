class_name InputRemapButton extends Button
## Ripped from Mostly Mad Productions https://www.youtube.com/watch?v=of9O44xr0Go

@export var action : String
@export var action_event_index : int = 0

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

func _ready() -> void:
	toggle_mode = true
	_toggled(false)

func _toggled(toggled_on: bool) -> void:
	
	# Don't run the function if the action hasn't been set OR if an action with that name doesn't exist in the InputMap.
	if action.is_empty() == true or InputMap.has_action(action) == false:
		return
	
	if toggled_on == true:
		text = "Press Key..."
		return
		
	if action_event_index >= InputMap.action_get_events(action).size():
		text = "Unassigned"
		return
		
	var input_event : InputEvent = InputMap.action_get_events(action)[action_event_index]
	
	if input_event is InputEventJoypadButton:
		if CONTROLLER_LABELS.has(input_event.button_index) == true:
			text = CONTROLLER_LABELS[input_event.button_index]
		else:
			text = "Button " + str(input_event.button_index)
	elif input_event is InputEventKey:
		if input_event.physical_keycode != 0:
			text = OS.get_keycode_string(input_event.physical_keycode)
		else:
			text = OS.get_keycode_string(input_event.keycode)
	pass

func _unhandled_input(event: InputEvent) -> void:
	
	# Don't run the function if the action doesn't exist in the input map
	# or if the button isn't pressed.
	if InputMap.has_action(action) == false or is_pressed() == false:
		return
	
	# Check if the button has been pressed and if the event was either a Key or a Controller button.
	if event.is_pressed() and (event is InputEventKey or event is InputEventJoypadButton):
		
		var action_events_list = InputMap.action_get_events(action)
		if action_event_index < action_events_list.size():
			InputMap.action_erase_event(action, action_events_list[action_event_index])
		
		InputMap.action_add_event(action, event)
		
		action_event_index = InputMap.action_get_events(action).size()-1
		button_pressed = false
		release_focus()
		return
