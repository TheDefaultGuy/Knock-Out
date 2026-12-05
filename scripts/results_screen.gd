extends Control

const CHARACTER_SELECTION_MENU = preload("uid://bvyokq5qbudmq")

@onready var main_menu: Button = %MainMenu
@onready var demo: Button = %Demo

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	main_menu.grab_focus()
	# Does the math to convert the seconds to M:SS:MSS format.
	@warning_ignore("integer_division")
	var minutes: int = int(TimeKeeper.delta_time) / 60
	var seconds: int = int(fmod(TimeKeeper.delta_time, 60))
	var milliseconds : int = int((TimeKeeper.delta_time - int(TimeKeeper.delta_time)) * 1000)
	var time_left = str( "%d'%02d\"%03d" % [minutes, seconds, milliseconds])
	
	
	match Global.winner:
		Global.WinnerEnum.PLAYER:
			%Label.text = str("You won!\n Points: ", PointsManager.points, "\n", str(time_left))
			
		Global.WinnerEnum.ENEMY:
			%Label.text = str("You Lost :(\n Points: ", PointsManager.points)
		
		_:
			%Label.text = str("Ran out of time\n Points: ", PointsManager.points)

func _on_main_menu_pressed() -> void:
	SceneChanger.change_scene(load("uid://bvyokq5qbudmq"), self)


func _on_demo_pressed() -> void:
	pass # Replace with function body.
