extends Control

@onready var inputs_container: GridContainer = %InputsContainer
const INPUT_REMAP_BUTTON = preload("uid://be432awlg8md7")

@onready var reset: Button = %reset

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for action in InputMap.get_actions():
		if action.contains("ui_") == true or action.containsn("Dialogic") == true:
			continue
		var remap_button : HBoxContainer = INPUT_REMAP_BUTTON.instantiate()
		remap_button.action = action
		inputs_container.add_child(remap_button)

func _on_reset_pressed() -> void:
	InputMap.load_from_project_settings()
	get_tree().call_group("InputRemapButton", "update_input_labels")
	
	SettingsManager.save_settings()


func _on_visibility_changed() -> void:
	if visible == true:
		grab_focus()
