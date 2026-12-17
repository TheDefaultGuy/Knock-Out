@icon("res://assets/icons/IconParkSolidArena.svg")

class_name Arena extends Node2D
## The main scene where fights take place.
##
## You can select the player and enemy scenes.

const RESULTS_SCREEN = preload("uid://b4unduv261ia0")
const CHARACTER_SELECTION_MENU = preload("uid://bvyokq5qbudmq")

@export_category("Fighters")
## Place the [Player] or the controllable fighter node here.
@export var player_scene : PackedScene = null

## Place the [Enemy] node here.
@export var enemy_scene : PackedScene = null

## Curve dictating how the slow motion easing will be like.
@export var slow_motion_curve : Curve

## Stores the [Player] node/scene.
static var player_node : Node2D = null

## Stores the [Enemy] node/scene.
static var enemy_node : Node2D = null

## Stores whether it's currently slow motion or not.
var is_slow_motion : bool = false

## Stores the delta time that has passed in slow motion.
## Sampled by the [member slow_motion_curve].
var slow_mo_time_passed : float = 0.0

@onready var fight_logic_component : FightLogicComponent = %FightLogicComponent
@onready var match_settings : MatchSettings = %MatchSettings
@onready var demo_recorder: DemoVCR = %DemoVCR
@onready var settings: Control = %Settings
@onready var fighters_canvas_layer: CanvasLayer = %FightersCanvasLayer
@onready var arena_ui: ArenaUI = %ArenaUI
@onready var sound_effects_component: SoundEffectsComponent = %SoundEffectsComponent

@onready var fighter_introduction: Control = $CanvasLayer/FighterIntroduction


## Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	FightValues.reset_everything()
	
	# Instantiates the player and enemy packed scenes into nodes.
	player_node = player_scene.instantiate()
	enemy_node = enemy_scene.instantiate()
	
	# Adds the nodes as children.
	fighters_canvas_layer.add_child(player_node)
	fighters_canvas_layer.add_child(enemy_node)
	
	FightSignals.enemy_knocked_down_signal.connect(slow_down_effect)
	FightSignals.player_knocked_down_signal.connect(slow_down_effect)
	
	FightSignals.go_to_results_screen_signal.connect(SceneChanger.change_scene.bind(RESULTS_SCREEN, self))
	FightSignals.star_awarded_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["star_awarded"], self))
	FightSignals.resume_fighting_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["fight"], self))
	FightSignals.star_awarded_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["star_awarded"], self))
	FightSignals.resume_fighting_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["fight"], self))
	
	FightValues.is_fight_over = false
	
	if match_settings == null:
		printerr(self.name, ": Match Settings Component has not been assigned.")
	if fight_logic_component == null:
		printerr(self.name, ": Fight Logic Component has not been assigned.")
	
	arena_ui.connect_signals()

func _exit_tree() -> void:
	FightSignals.go_to_results_screen_signal.disconnect(SceneChanger.change_scene)
	FightSignals.star_awarded_signal.disconnect(SFXPlayer.play_sound_effect)
	FightSignals.resume_fighting_signal.disconnect(SFXPlayer.play_sound_effect)
	FightSignals.star_awarded_signal.disconnect(SFXPlayer.play_sound_effect)
	FightSignals.resume_fighting_signal.disconnect(SFXPlayer.play_sound_effect)

func _physics_process(delta: float) -> void:
	if is_slow_motion == true:
		
		# Update how much time has passed by adding the delta.
		slow_mo_time_passed += delta
		
		# Samples the slow motion curve to achieve the slow motion effect.
		Engine.time_scale = slow_motion_curve.sample(slow_mo_time_passed)
		
		# If time scale is back to normal, then it's no longer slow motion.
		if Engine.time_scale == 1.0: 
			if Arena.player_node.is_knocked_down == true and Arena.enemy_node.is_knocked_down == false:
				SoundEffectsComponent.change_BGM(preload("uid://bfyleaq7vbuwm"))
				
			elif Arena.enemy_node.is_knocked_down == true and Arena.player_node.is_knocked_down == false:
				SoundEffectsComponent.change_BGM(preload("uid://b8lrgkks2gpqr"))
				
			SoundEffectsComponent.background_music.play()
			SFXPlayer.play_sound_effect(SFXPlayer.sfx_library["knockdown"], self)
			is_slow_motion = false
			return

#func _exit_tree() -> void:
	#FightSignals.go_to_results_screen_signal.disconnect(SceneChanger.change_scene.bind(RESULTS_SCREEN, self))

## Sets [member is_slow_motion] to [code]true[/code] and resets [member slow_mo_time_passed] back to 0.0 so that the [member slow_motion_curve] can be sampled.
func slow_down_effect() -> void:
	SoundEffectsComponent.background_music.stop()
	SFXPlayer.play_sound_effect(SFXPlayer.sfx_library["hardhit"], self)
	
	slow_mo_time_passed = 0.0
	is_slow_motion = true

func _input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("pause"):
		pause_fight()

func pause_fight() -> void:
	settings.visible = !settings.visible
	FightSignals.pause_game_signal.emit()
	get_tree().paused = !get_tree().paused
	
func _notification(what: int) -> void:
	if OS.has_feature("mobile") == false:
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		pause_fight()
