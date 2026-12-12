extends HBoxContainer

var action : String

@onready var action_label: Label = $ActionLabel
@onready var input_remap_button: InputRemapButton = $InputRemapButton

func _ready() -> void:
	action_label.text = action.capitalize()
	input_remap_button.action = action
	input_remap_button._toggled(false)
	focus_mode = Control.FOCUS_ALL
	
