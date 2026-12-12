extends Control

#const RESOLUTIONS : Dictionary[String, Array] = {
#	"16:9" : [Vector2i(1280, 720), Vector2i(1600, 900),Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)],
#	"16:10" : [Vector2i(1280, 800), Vector2i(1440, 900), Vector2i(1680, 1050), Vector2i(1920, 1200), Vector2i(2560, 1600), Vector2i(2880, 1800)],
#}

const RESOLUTIONS : Array = [Vector2i(1280, 720), Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160)]


@onready var master_slider: HSlider = %MasterSlider
@onready var music_slider: HSlider = %MusicSlider
@onready var sfx_slider: HSlider = %SFXSlider
@onready var main_menu: Button = %MainMenu
@onready var retry_fight: Button = %RetryFight


@onready var v_sync: CheckBox = %VSync
@onready var display_mode: OptionButton = %DisplayMode
@onready var max_fps: SpinBox = %"Max FPS"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	SettingsManager.load_settings(self)
	update_ui_values()
	
func update_ui_values() -> void:
	master_slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Master"))
	music_slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Music"))
	sfx_slider.value = AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("SFX"))
	master_slider.grab_focus()
	
	v_sync.button_pressed = DisplayServer.window_get_vsync_mode()
	display_mode.selected = display_mode.get_item_index(DisplayServer.window_get_mode())
	max_fps.value = Engine.max_fps
	
	#resolution.clear()
	#for entry in RESOLUTIONS:
	#	resolution.add_item(str(entry.x) + "×" + str(entry.y))
	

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
	update_ui_values()

func _on_display_mode_item_selected(index: int) -> void:
	match index:
		0:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		1:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


func _on_v_sync_toggled(toggled_on: bool) -> void:
	if toggled_on == true:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		return
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


func _on_spin_box_value_changed(value: float) -> void:
	Engine.max_fps = int(value)


func _on_resolution_item_selected(index: int) -> void:
	if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MAXIMIZED:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(RESOLUTIONS[index])
	print(DisplayServer.window_get_size())
