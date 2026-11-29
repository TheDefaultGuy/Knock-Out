@icon("res://assets/icons/MingcuteStopwatch2Fill.svg")
class_name TimeKeeper extends Node

signal time_is_up_signal

## Stores the current round time in seconds.
static var delta_time : float = 0.0

## Stores if the the fight is paused or not.
var delta_time_pause : bool = true

## Stores the match has started and the time is finally being counted.
var delta_time_started : bool = false

## Stores if the delt
var current_pause : bool = false
var stored_pause : bool = false

func _ready() -> void:
	delta_time_pause = true
	delta_time_started = false
	delta_time = 0.0
	
	FightManager.enemy_knocked_down_signal.connect(toggle_pause)
	FightManager.player_knocked_down_signal.connect(toggle_pause)
	FightManager.resume_fighting_signal.connect(toggle_pause)

func _physics_process(delta: float) -> void:
	
	# Checks if it has to pause the timer.
	# This is done to sync up the signals so that the time gets paused on a physics process loop.
	if current_pause != stored_pause:
		toggle_round_timer()
		stored_pause = current_pause
		return
	
	if delta_time_started == true and delta_time_pause == false:
		delta_time = (delta_time + delta)

	# Checks if the time is over.
	if delta_time >= owner.match_settings.round_length:
		delta_time_pause = true
		delta_time = owner.match_settings.round_length
		time_is_up_signal.emit()
		
	update_timer_label(delta_time)

## Just toggles [member current_pause]
func toggle_pause() -> void:
	current_pause = !current_pause

## Pauses/unpauses the [member round_timer] and starts it if it's stopped.
func toggle_round_timer() -> void:
	print_rich("[b]⌚ Time Keeper:[/b] Toggling round timer...")
	
	# Handles starting the timer for the first time in the fight
	if delta_time_pause == true and delta_time_started == false:
		
		# Sets the delta time to zero so that it always consistently starts at a refence value
		delta_time = 0.0
		
		# Unpauses delta time so that it can start counting.
		delta_time_pause = false
		
		# Sets delta_time_started to true so that it knows that the match started.
		delta_time_started = true
		
		return
	
	# If the timer has been started already, then toggle the pause.
	delta_time_pause = !delta_time_pause

func update_timer_label(round_time : float) -> void:
	# Does the math to convert the seconds to M:SS:MSS format.
	@warning_ignore("integer_division")
	var minutes: int = int(round_time) / 60
	var seconds: int = int(fmod(round_time, 60))
	var milliseconds : int = int((round_time - int(round_time)) * 1000)
	owner.arena_ui.time_left_label.text = str( "%d'%02d\"%03d" % [minutes, seconds, milliseconds])
