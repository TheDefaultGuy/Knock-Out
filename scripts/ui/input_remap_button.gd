class_name InputRemapButton extends Button
## Ripped from Mostly Mad Productions https://www.youtube.com/watch?v=of9O44xr0Go

var action : StringName

var action_event_index : int = 0

const MNK_EVENT_INDEX : int = 0
const CONTROLLER_EVENT_INDEX : int = 1

var controller_icon : ControllerIconTexture

func _ready() -> void:
	toggle_mode = true
	#_toggled(false)
	controller_icon = ControllerIconTexture.new()
	update_input_labels()


func _toggled(toggled_on: bool) -> void:
	
	
	# Don't run the function if the action hasn't been set OR if an action with that name doesn't exist in the InputMap.
	if action.is_empty() == true or InputMap.has_action(StringName(action)) == false:
		return
	
	if toggled_on == true:
		
		controller_icon.path = ""
		text = "Press Key..."
		disabled = true
		#mouse_filter = Control.MOUSE_FILTER_PASS
		return
		
	if action_event_index >= InputMap.action_get_events(action).size():
		text = "Unassigned"
		return
		
	update_input_labels()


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
		#release_focus()
		update_input_labels()
		return

func update_input_labels() -> void:
	controller_icon.path = action
	text = ""
	icon = controller_icon
	return
