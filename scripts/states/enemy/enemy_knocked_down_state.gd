@tool
@icon("res://assets/icons/StreamlineSleepSolid.svg")

class_name EnemyKnockedDown extends State
## This is the state in which the [Enemy] is knocked down.
##
## It is a required state for all [Enemy].

## The rate in which the chance to do a failed get up animation increases so that it performs the minimum amount.
const CHANCE_INCREASE_INCREMENT : float = 4.0

const WAIT_BUFFER : float = 0.5

## The minimum amount of time in seconds the enemy will get up from being knocked down.
@export_range(1.0, 9.0, 1.0, "suffix:s") var min_getup_time : float = 1.0 :
	set(value):
		min_getup_time = value
		
		# Makes sure that max_getup_time is always greater than
		# or at at least equal to min_getup_time
		if max_getup_time < min_getup_time:
			max_getup_time = min_getup_time


## The maximum amount of time in seconds the enemy will get up from being knocked down.
@export_range(1.0, 9.0, 1.0, "suffix:s") var max_getup_time : float = 8.0 :
	set(value):
		max_getup_time = value
		
		# Makes sure that max_getup_time is always greater than
		# or at at least equal to min_getup_time
		if max_getup_time < min_getup_time:
			max_getup_time = min_getup_time

@export var does_failed_get_up : bool = true

## The minimum amount of failed get up attempts the Enemy will perform when knocked down.
## This works by increasing the chance as time goes untill there isn't enough time left for another failed failed attempt.
@export_range(1, 4, 1) var min_failed_attempts : int = 1

## The chance the enemy will do a failed get up animation during each second of the [member get_up_timer]
@export_range(0.0, 40.0, 5.0, "suffix:%") var chance_for_failed_attempt : float = 10.0

## The timer used to count the get up time.
var get_up_timer : Timer = null

## Stores the [param wait_time] of the [member get_up_timer] for readability.
var get_up_wait_time : float = 0.0

## Stores the [param time_left] of the [member get_up_timer] for comparision.
var stored_time_left : float = 0.0

## Stores how many failed get up attempts the [Enemy] has done.
var stored_attempts : int = 0

var check_count : int = 0

#ar roll_value : float = 0.0

func _ready() -> void:
	get_up_timer = TimerCreator.create_timer_and_add_as_child("Get Up Timer", true, 1.0, false, self)


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint(): # Only Runs the function in-game and not the editor
		return
	if state_machine.current_state == self and get_up_timer.is_stopped() == false:
		#print("\nget_up_timer.time_left: ", get_up_timer.time_left)
		#print("stored_time_left: ", stored_time_left)
		handle_failed_get_up()

func enter() -> void:
	print_rich("[color=orange][b]Enemy Entered State: [/b][/color]", self.name)
	
	AnimationManager.force_play_animation("knockdown", self)
	
	FightValues.enemy_ready_status = false
	
	FightSignals.resume_fighting_signal.connect(transition_to_previous_state)
	
	animation_tree.animation_finished.connect(check_finished_animation)
	animation_tree.animation_started.connect(check_started_animation)
	get_up_timer.timeout.connect(play_get_up_animation)
	get_up_timer.paused = true
	stored_time_left = 0.0
	
	stored_attempts = 0

func exit() -> void:
	FightSignals.resume_fighting_signal.disconnect(transition_to_previous_state)
	get_up_timer.stop()
	animation_tree.animation_finished.disconnect(check_finished_animation)
	animation_tree.animation_started.disconnect(check_started_animation)
	
	if get_up_timer.timeout.is_connected(play_get_up_animation) == true:
		get_up_timer.timeout.disconnect(play_get_up_animation)

## Plays the get up animation to leave state.
func play_get_up_animation() -> void:
	print_rich(str("[color=yellow]", self.name,"[/color]:  Traveling to: get_up"))
	anim_state_machine.travel("get_up")
	get_up_timer.paused = true
	get_up_timer.stop()
	#await get_tree().create_timer(WAIT_BUFFER).timeout
	#FightSignals.pause_ko_count_signal.emit()

func handle_failed_get_up() -> void:
	if stored_time_left > ceilf(get_up_timer.time_left):
		
		stored_time_left = ceilf(get_up_timer.time_left)
		
		# Used to guarantee the minimum amount of failed get up attempts
		var min_attempts_guarantee : float = (min_failed_attempts / max(1.0, (ceilf(get_up_timer.time_left) - 1.0))) * 100.0
		
		# Grabs a value from 0 to 100 to then compare to the chance_for_failed_attempt
		var roll_value : float = RandomManager.get_remapped_float(0.0, 100.0)
		
		var modified_chance : float = chance_for_failed_attempt + (CHANCE_INCREASE_INCREMENT * check_count)
		
		if stored_attempts < min_failed_attempts:
			modified_chance = max(min_attempts_guarantee, modified_chance)
		
		print("CHANCE: ", modified_chance)
		
		if modified_chance >= roll_value:
			play_failed_get_up_animation()
			stored_attempts += 1
			check_count = 0
			return
			
		check_count += 1
	return


func play_failed_get_up_animation() -> void:
	print_rich("[color=orange][b]Enemy KnockedDown State:[/b][/color] Playing Failed Get Up Animation...")
	
	#await get_tree().create_timer(WAIT_BUFFER).timeout
	get_up_timer.paused = true
	anim_state_machine.start("get_up_failed", true)
	
	# Pauses the Count and the timer
	FightSignals.pause_ko_count_signal.emit()


func start_get_up_timer() -> void:
	
	# Emits the signal so that it starts playing the KO Count animation.
	FightSignals.start_ko_count_signal.emit()
	
	# Grabs a random number between min_getup_time and max_getup_time
	# Then rounds it to the nearest whole number.
	
	get_up_wait_time = RandomManager.get_remapped_float(min_getup_time - 1.0, max_getup_time - 1.0) # - 1.0 because the actual timer is started a second later.
	print(get_up_wait_time)
	
	if owner.instant_kd_component.is_fully_knocked_out == true:
		get_up_wait_time = 10.0
		
	if FightValues.enemy_kd_count == FightValues.MAX_KD_COUNT:
		print_rich("[color=orange][b]Enemy KnockedDown State:[/b][/color] Not getting up.")
		get_up_timer.timeout.disconnect(play_get_up_animation)
		return
	
	print_rich("[color=orange][b]Enemy KnockedDown State:[/b][/color] Starting Get Up Timer")
	
	
	
	await get_tree().create_timer(WAIT_BUFFER).timeout
	# Starts the get up timer.
	get_up_timer.start(get_up_wait_time)
	get_up_timer.paused = false
	stored_time_left = get_up_timer.time_left + 1.0

func check_started_animation(animation : String) -> void:
	if animation.contains("get_up") == true and animation.contains("failed") == false:
		health_component.reset_hp()
		return


func check_finished_animation(animation : String) -> void:
	
	if animation.contains("knockdown") == true:
		start_get_up_timer()
		return
		
	#elif animation.contains("get_up") == true and animation.contains("failed") == false:
		#health_component.reset_hp()
		#return
		
	elif animation.contains("return_to_fight") == true:
		FightValues.enemy_ready_status = true
		print_rich("[color=orange][b]Enemy KnockedDown State:[/b][/color] Enemy is ready to fight.")
		return
	
	elif animation.contains("get_up") == true and animation.contains("failed") == true:
		FightSignals.pause_ko_count_signal.emit()
		get_up_timer.paused = false
		return
