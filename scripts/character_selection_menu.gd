extends Control

var arena_scene = load("uid://b2o12w57mpc12")

var RICK_BRUISER = load("uid://c4mjuykvitlyo")
var NICK_BRUISER = load("uid://7858o2inqkak")
var NICK_BRUISER_DEBUG = load("uid://ci641r2v5mxlg")
const FIGHTER_INTRODUCTION = preload("uid://8nogu2lm8ny6")

@onready var settings: Control = %Settings
@onready var button: Button = %Button

func _ready() -> void:
	SettingsManager.load_settings(self)
	button.grab_focus()
	#if OS.is_debug_build() == true:
		#SceneChanger.change_scene(arena_scene, self)
		#FightValues.reset_everything()
		#return
	settings.retry_fight.visible = false
	settings.visible = false

func _on_button_pressed() -> void: # Nick
	SceneChanger.change_to_fighter_intro(NICK_BRUISER, self)
	
	#SceneChanger.change_to_arena(NICK_BRUISER, self, false)
	RandomManager.generate_seed()
	#FightValues.reset_everything()

func _on_button_2_pressed() -> void:
	SceneChanger.change_to_fighter_intro(RICK_BRUISER, self)
	RandomManager.generate_seed()
	#FightValues.reset_everything()


func _on_button_3_pressed() -> void:
	SceneChanger.change_to_fighter_intro(NICK_BRUISER_DEBUG, self)
	RandomManager.generate_seed()
	#FightValues.reset_everything()

func _on_button_4_pressed() -> void:
	DemoFileManager._load_demo(self)


func _on_settings_pressed() -> void:
	settings.visible = true
