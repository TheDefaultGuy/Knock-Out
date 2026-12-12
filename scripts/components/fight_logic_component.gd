@icon("res://assets/icons/IconParkSolidBranchTwo.svg")
class_name FightLogicComponent extends Node
## Handles the logic of the fight itself.
##
## Handles the winner, the round time, the KO count, determining when the fight is over, etc...


const RESULTS_SCREEN = preload("uid://b4unduv261ia0")
const CHARACTER_SELECTION_MENU = preload("uid://bvyokq5qbudmq")

## Stores which number Animation the KD count is at.
var kd_count : int = 1

## Stores whether the KO Count is stopped.
var stop_count : bool = false

## Stores whether the KO Count is paused or not.
var pause_count : bool = false

@onready var time_keeper: TimeKeeper = %TimeKeeper


@onready var animation_player: AnimationPlayer = %AnimationPlayer

func _ready() -> void:
	
	FightSignals.start_ko_count_signal.connect(start_ko_count)
	FightSignals.fighter_got_up_signal.connect(stop_ko_count)
	
	FightSignals.pause_ko_count_signal.connect(pause_ko_count)
	time_keeper.time_is_up_signal.connect(_on_round_timer_timeout)
	animation_player.animation_finished.connect(next_count)

func next_count(anim_name : StringName) -> void:
	
	# If the ko count has been paused,
	# then wait for the pause signal before playing the next count animation
	if pause_count == true:
		await FightSignals.pause_ko_count_signal
	
	if anim_name.is_valid_int() == false:
		return
	if stop_count == true:
		return
	
	kd_count += 1
	animation_player.play(str(kd_count))

## Plays the KO Count animation in the animation player.
func start_ko_count() -> void:
	kd_count = 1
	stop_count = false
	pause_count = false
	# If the fight's still going, play the regular KO count animation.
	if FightValues.is_fight_over == false:
		print_rich("[b]🧠 Fight Logic Component:[/b] Starting KO count...")
		animation_player.play("1")
		
	# If one of the fighters has 3 Knockdowns, meaning the fight is already over,
	# then play the TKO animation.
	elif FightValues.is_fight_over == true:
		animation_player.play("TKO")

## Pauses the KO count animation. Used for failed get ups.
func pause_ko_count() -> void:
	pause_count = !pause_count


## Stops the KO Count animation.
func stop_ko_count() -> void:
	stop_count = true
	pause_count = false
	# Waits a little to avoid cutting the voicelines.
	await get_tree().create_timer(1.5).timeout
	animation_player.play("RESET")

## Functions called be the TKO and KO Count animations.
## Handles setting the winner of the fight.
func end_fight() -> void:
	print_rich("[b]🧠 Fight Logic Component:[/b] Fighter could not get up.")
	
	
	FightValues.is_fight_over = true
	await get_tree().create_timer(2.0).timeout
	
	stop_ko_count()
	match true:
		Arena.player_node.is_knocked_down:
			KO.winner = KO.WinnerEnum.ENEMY
			
		Arena.enemy_node.is_knocked_down:
			KO.winner = KO.WinnerEnum.PLAYER
	print_rich("[b]🧠 Fight Logic Component:[/b] Winner: ", KO.WinnerEnum.find_key(KO.winner))
	SFXPlayer.play_sound_effect(SFXPlayer.sfx_library["bell"], self.owner)
	FightSignals.fight_is_over_signal.emit()

## Handles what to do when the round timer has reached zero.
func _on_round_timer_timeout() -> void:
	SFXPlayer.play_sound_effect(SFXPlayer.sfx_library["bell"], self.owner)
	FightSignals.fight_is_over_signal.emit()
	
	FightValues.is_fight_over = true
	get_tree().paused = true
	print_rich("[b]🧠 Fight Logic Component:[/b] Round is over; Time is up.")
	SceneChanger.change_scene(RESULTS_SCREEN, self)
