@icon("res://assets/icons/MaterialSymbolsSoundDetectionLoudSound.svg")

class_name SoundEffectsComponent extends Node

## This is the component that handles playing the general sound effects.
##
## This is used to play sound effects that are not exclusive to fighters and attacks.
## For example, it should be used for sound effects like: succesful hits, dodges, blocks, gaining a star, being stunned, etc...



const KO_BGM = preload("uid://cwd0ahjeaqarg")
const PLAYERKD = preload("uid://bfyleaq7vbuwm")
const ENEMYKD = preload("uid://b8lrgkks2gpqr")
const MATCH_BGM = preload("uid://brui86684be3y")

static var background_music : AudioStreamPlayer = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	background_music = AudioStreamPlayer.new()
	background_music.stream = MATCH_BGM
	background_music.autoplay = true
	background_music.bus = &"Music"
	add_child(background_music)
	background_music.play()
	
	#FightSignals.enemy_knocked_down_signal.connect(change_BGM.bind(KO_BGM))
	#FightSignals.player_knocked_down_signal.connect(change_BGM.bind(KO_BGM))
	FightSignals.fighter_got_up_signal.connect(change_BGM.bind(MATCH_BGM))


static func change_BGM(new_bgm):
	if background_music.stream != new_bgm:
		background_music.stream = new_bgm
		background_music.play()
