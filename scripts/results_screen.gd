extends Control

const CHARACTER_SELECTION_MENU = preload("uid://bvyokq5qbudmq")

@onready var main_menu: Button = %MainMenu
@onready var demo: Button = %Demo

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	
	var time_left = TimeKeeper.format_time(TimeKeeper.delta_time)
	
	match KO.winner:
		KO.WinnerEnum.PLAYER:
			%Label.text = str("You won!\n Points: ", PointsManager.points, "\n", str(time_left))
			
		KO.WinnerEnum.ENEMY:
			%Label.text = str("You Lost :(\n Points: ", PointsManager.points)
		
		_:
			%Label.text = str("Ran out of time\n Points: ", PointsManager.points)

func _on_main_menu_pressed() -> void:
	SceneChanger.change_scene(load("uid://bvyokq5qbudmq"), self)


func _on_demo_pressed() -> void:
	DemoFileManager._load_demo(self)
	
func _ready() -> void:
	main_menu.grab_focus()
