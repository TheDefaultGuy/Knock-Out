@icon("res://assets/icons/MdiGamepad.svg")
extends Node

## Stores what is the current device that the user is currently using.
var device_type : DeviceTypeEnum :
	set(value):
		if device_type != value:
			device_type = value
			print("Device Type: ", DeviceTypeEnum.find_key(device_type))

## Stores the brand of the controller the user currently has.
var controller_brand : ControllerBrandEnum :
	set(value):
		if controller_brand != value:
			controller_brand = value

## Enum that holds the different possible controller brands.
enum ControllerBrandEnum {
	
	## Playstation controllers. Dualshock and Dualsense.
	PLAY_STATION,
	
	## Xbox controllers.
	XBOX,
	
	## Steam controller.
	STEAM,
	
	# Generic Plug and play controller.
	GENERIC,
}

## Enum that holds the values for the 2 kinds of input methods/devices.
enum DeviceTypeEnum {
	
	CONTROLLER,
	
	MOUSE_AND_KEYBOARD,
}


func _input(event: InputEvent) -> void:
	
	match event:
		
		 # Checks if the event is controller related.
		_ when event is InputEventJoypadMotion or event is InputEventJoypadButton:
			
			# Filters out stick drift
			if event is InputEventJoypadMotion and abs(event.axis_value) < 0.2:
				return
			
			update_controller_brand(event)
			
			device_type = DeviceTypeEnum.CONTROLLER
			return
			
		 # Checks if the event is mouse or keyboard related.
		_ when event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
			
			# Filters out super small mouse movement.
			if event is InputEventMouseMotion and abs(event.screen_relative.length()) < 3.0:
				return
				
			device_type = DeviceTypeEnum.MOUSE_AND_KEYBOARD
			return


func update_controller_brand(event: InputEvent) -> void:
	
	var controller_name : String = Input.get_joy_name(event.device).to_lower()
	
	if controller_name.contains("dualsense") == true or controller_name.contains("dualshock") == true:
		controller_brand = ControllerBrandEnum.PLAY_STATION
		return
			
	elif controller_name.contains("xbox") == true or controller_name.contains("xinput") == true:
		controller_brand = ControllerBrandEnum.XBOX
		return
			
	else:
		controller_brand = ControllerBrandEnum.GENERIC
		return
