extends HBoxContainer
class_name Input_Row
@onready var action: Label = %action
@onready var button: Button = %button

func _ready() -> void:
	button.toggle_mode = true
