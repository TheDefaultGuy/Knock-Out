extends Control

@onready var inputs_container: GridContainer = %InputsContainer
const INPUT_REMAP_BUTTON = preload("uid://be432awlg8md7")

@onready var reset: Button = %reset
@onready var punch_heights: CheckBox = %PunchHeights
@onready var block_heights: CheckBox = %BlockHeights

var hidden_actions : Dictionary[String, bool] = {
	"block" : true,
	"block_upper" : false,
	"block_lower" : false,
	"right_punch" : true,
	"left_punch" : true,
	"right_punch_lower" : false,
	"right_punch_upper" : false,
	"left_punch_lower" : false,
	"left_punch_upper" : false,
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for action in InputMap.get_actions():
		if action.contains("ui_") == true or action.containsn("Dialogic") == true:
			continue
		var remap_button : HBoxContainer = INPUT_REMAP_BUTTON.instantiate()
		remap_button.action = action
		inputs_container.add_child(remap_button)
	update_binding_visibility()

func _on_reset_pressed() -> void:
	InputMap.load_from_project_settings()
	get_tree().call_group("InputRemapButton", "update_input_labels")
	
	SettingsManager.save_settings()


func _on_visibility_changed() -> void:
	if visible == true:
		grab_focus()

func update_binding_visibility() -> void:
	for child in inputs_container.get_children():
		
		if child.action in hidden_actions.keys():
			child.visible = hidden_actions[child.action]
			continue

## Sets the visibility values of these actions when the settings for it gets updated.
func _on_block_heights_toggled(toggled_on: bool) -> void:
	hidden_actions["block"] = !toggled_on
	hidden_actions["block_upper"] = toggled_on
	hidden_actions["block_lower"] = toggled_on
	update_binding_visibility()

## Sets the visibility values of these actions when the settings for it gets updated.
func _on_punch_heights_toggled(toggled_on: bool) -> void:
	hidden_actions["right_punch"] = !toggled_on
	hidden_actions["left_punch"] = !toggled_on
	
	hidden_actions["right_punch_lower"] = toggled_on
	hidden_actions["right_punch_upper"] = toggled_on
	hidden_actions["left_punch_lower"] = toggled_on
	hidden_actions["left_punch_upper"] = toggled_on
	update_binding_visibility()
