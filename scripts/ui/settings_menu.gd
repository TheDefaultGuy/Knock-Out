extends Control

@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var main_menu: Button = %MainMenu
@onready var retry_fight: Button = %RetryFight
@onready var input_grid: GridContainer = %InputGrid

const INPUT_REMAP_BUTTON = preload("uid://be432awlg8md7")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	master_slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))
	music_slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Music"))
	sfx_slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("SFX"))
	master_slider.grab_focus()
	
	SettingsManager.load_settings(self)

	var custom_actions : Array[StringName] = []
	
	for action in InputMap.get_actions():
		if action.contains("ui_") == false:
			
			
			custom_actions.append(action)
	
	for action in custom_actions:
		var remap_button : Node = INPUT_REMAP_BUTTON.instantiate()
		remap_button.action = action
		input_grid.add_child(remap_button)

func _on_master_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Master"), value)

func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("Music"), value)

func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index("SFX"), value)

func _on_main_menu_pressed() -> void:
	SceneChanger.change_to_main_menu(self)

func _on_retry_fight_pressed() -> void:
	SceneChanger.change_to_arena(owner.enemy_scene, self, DemoVCR.status)

func _on_apply_1_pressed() -> void:
	SettingsManager.save_settings()

func _on_apply_2_pressed() -> void:
	SettingsManager.save_settings()


func _on_load_pressed() -> void:
	SettingsManager.load_settings(self)
