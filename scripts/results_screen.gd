extends Control

const CHARACTER_SELECTION_MENU = preload("uid://bvyokq5qbudmq")

@onready var main_menu: Button = %MainMenu
@onready var demo: Button = %Demo

@onready var win_status: Label = %WinStatus
@onready var points: Label = %Points
@onready var time: Label = %Time

# Called when the node enters the scene tree for the first time.
func _enter_tree() -> void:
	
	var time_left = TimeKeeper.format_time(TimeKeeper.delta_time)
	
	match KO.winner:
		KO.WinnerEnum.PLAYER:
			%WinStatus.text = "Winner" # PointsManager.points, "\n", str(time_left))
			%Points.text = "Points: " + str(PointsManager.points)
			%Time.text = "Time: " + str(time_left)
			
		KO.WinnerEnum.ENEMY:
			%WinStatus.text = "Looser"
			%Points.text = "Points: " + str(PointsManager.points)
			%Time.text = "Time: " + str(time_left)
			
		_:
			%WinStatus.text = "Timeout"
			%Points.text = "Points: " + str(PointsManager.points)
			%Time.text = "Time: " + str(time_left)

func _on_main_menu_pressed() -> void:
	SceneChanger.change_scene(load("uid://bvyokq5qbudmq"), self)


func _on_demo_pressed() -> void:
	DemoFileManager._load_demo(self)
	
func _ready() -> void:
	main_menu.grab_focus()
