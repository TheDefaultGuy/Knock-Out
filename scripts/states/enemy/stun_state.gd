@tool
@icon("res://assets/icons/EmojioneMonotoneDizzy.svg")
class_name StunState extends State

## This is the state in which the enemy is stunned and can't fight back.
##
## It is a required state for all [Enemy].[br]
## 
## The stun behavior is customizable:[br]
## FIXED TIMER DURATION: after a given amount of time,
## The enemy will automatically leave the stun state, regardless of how many punches the player lands.
## [br]FIXED NUMBER OF PUNCHES: which means that stun will allow the player to land a given number of punches guaranteed.
## If the player stops attacking for some reason, it'll leave the stun state after the given stun duration has elapsed.
## [br]INCREASING_NUMBER_OF_PUNCHES : Instead of a fixed number of punches, it'll only allow a small number of punches at first,
## but every time the enemy enters the stun state, the amount of punches they'll allow will increase by one, until they reach the max desired cap.
## Basically, the more the enemy enters stun state during the match, the longer the stun will be.
## Resets after a new round.

#region Exported Variables and function that handles which variables to show.
## How stun will work/behave for the fighter.
enum StunBehaviorTypeEnum{
	
	## Stun will last a given amount of time.
	## After time is up, they will automatically switch state.
	FIXED_TIME_DURATION,
	
	## Stun will last for a fixed given number of punches, or after the given time has passed.
	## Every time a punch lands the timer for the stun duration will restart.
	FIXED_NUMBER_OF_PUNCHES,
	
	## Stun will last for a given number of punches,
	## but will increase by 1 for each time the enemy enters stun state.
	## The more the enemy enters stun, the longer stun will be for the rest of the match.
	## That, or after the given time has passed.
	## Every time a punch lands the timer for the stun duration will restart.
	INCREASING_NUMBER_OF_PUNCHES,
}

enum StunAnimationBehaviorEnum {
	
	## Only plays a single stunned animation.
	NORMAL,
	
	## Randomly chooses one of the custom stun animations.
	RANDOM,
	
	## Goes through each custom stun animations until looping back to the start.
	SEQUENCE_LOOP,
	
	## Goes through each custom stun animations then repeats the last animation until stun is over.
	SEQUENCE_REPEAT,
}

## When will stun reset the stun length.
enum ResetConditionEnum {
	
	## Will reset the stun length back to the minimum stun length after the [Player] gets knocked down.
	PLAYER_KNOCKED_DOWN = 1,
	
	## Will reset the stun length back to the minimum stun length after the [Enemy] gets knocked down.
	ENEMY_KNOCKED_DOWN = 2,
	
	## Will reset the stun length back to the minimum stun length after the [Enemy] blocks a punch.
	BLOCK = 4,
	
	## Will reset the stun length back to the minimum stun length after the stun timer runs out.
	STUN_TIMEOUT = 8,
	
	## Will reset the stun length back to the minimum stun length after the [Player] is hit.
	PLAYER_HIT = 16,
}

## Where the [member dizzy_particles] are going to be located with respect to the enemy's animated sprite.
const DIZZY_PARTICLES_POSITION : Vector2 = Vector2(0.0, -84.0)

const DIZZY_EFFECT = preload("uid://1gxun2up65jb")

@export_category("💫 Stun Behavior")

## How the enemy will behave during stun.
@export var stun_behavior : StunBehaviorTypeEnum = StunBehaviorTypeEnum.FIXED_TIME_DURATION: 
	set(value):
		stun_behavior = value
		notify_property_list_changed()

## This variable works slightly differently depending on what behavior is selected:
##
## FIXED_TIME_DURATION: How long stun lasts for in seconds before automatically changing to next state
## regardless of how many punches the player has landed.
## FIXED_NUMBER_OF_PUNCHES and INCREASING_NUMBER_OF_PUNCHES: How long does the player have to NOT punch for the enemy to recover automatically.
@export_range(0.6, 5.0, 0.2, "suffix:s") var stun_duration : float = 1.2

## The minimum amount of punches that stun will last for.
@export_custom(PROPERTY_HINT_NONE, "suffix:punches") var min_stun_length : int = 3 :
	# Makes sure the set value is more than or equal to the min_stun_length.
	set(value):
		min_stun_length = value
		if max_stun_length < value :
			max_stun_length = value

## The maximum amount of punches that stun will last for.
@export_custom(PROPERTY_HINT_NONE, "suffix:punches") var max_stun_length : int = 15 :
	# Makes sure the set value is more than or equal to the min_stun_length.
	set(value):
		if min_stun_length > value : 
			return
		max_stun_length = value

## The fixed amount of punches that stun will last for.
@export_custom(PROPERTY_HINT_NONE, "suffix:punches") var fixed_stun_length : int = 5

## The conditions that, when met, will cause the [member stun_punch_length] to rest back to [member min_stun_length]
@export_flags("Player Knocked Down", "Enemy Knocked Down", "Block", "Stun Timeout", "Player Hit") var reset_conditions : int = 0

@export_category("🎬 Stun Animations")

## How the enemy will behave during stun.
@export var animation_behavior : StunAnimationBehaviorEnum = StunAnimationBehaviorEnum.NORMAL: 
	set(value):
		animation_behavior = value
		notify_property_list_changed()

@export var custom_animations : Array[String] = ["stunned"]

@export_placeholder("stunned") var custom_stun_animation : String = ""

## Stores the next state that this state will transition too
var target_state : State

## How many punches the player has landed during this state.
var punch_count: int = 0

## How many punches the player can land before the enemy changes state.
var stun_punch_length: int = 0 :
	set(value):
		stun_punch_length = value
		print("STUN PUNCH LENGTH: ",stun_punch_length)

## Variable checked to see when to transition out of stun.
var stun_over : bool = false

var dizzy_particles : CPUParticles2D = null

## Timer used to keep track of how long the enemy has been in stun.
var stun_timer : Timer = null

## Stores how much damage the enemy has received during this state so far.
var damage_taken_so_far : float = 0.0

var animation_index : int = 0

@onready var animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D

## Handles showing and hiding applicable exported variables
func _validate_property(property: Dictionary) -> void: 
	if property.name == "fixed_stun_length" and stun_behavior != StunBehaviorTypeEnum.FIXED_NUMBER_OF_PUNCHES:
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "max_stun_length" and stun_behavior != StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES:
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "min_stun_length" and stun_behavior != StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES:
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "reset_conditions" and stun_behavior != StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES:
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "custom_animations" and animation_behavior == StunAnimationBehaviorEnum.NORMAL:
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "custom_stun_animation" and animation_behavior != StunAnimationBehaviorEnum.NORMAL:
		property.usage = PROPERTY_USAGE_NONE
#endregion

#region Ready, Enter, Exit, and Process functions.
func _ready() -> void:
	
	stun_timer = TimerCreator.create_timer_and_add_as_child("Stunned Timer", true, 0.0, false, self)
	
	# Sets the stun punch length based on the desired behavior.
	match stun_behavior:
		StunBehaviorTypeEnum.FIXED_NUMBER_OF_PUNCHES:
			stun_punch_length = fixed_stun_length
			
		StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES:
			reset_stun_length()
	
	dizzy_particles = DIZZY_EFFECT.instantiate()
	
	animated_sprite_2d.add_child(dizzy_particles)
	dizzy_particles.position = DIZZY_PARTICLES_POSITION
	dizzy_particles.local_coords = true
	
	# Connects the signal that corresponds to each selection reset condition.
	if reset_conditions & ResetConditionEnum.PLAYER_KNOCKED_DOWN:
		FightSignals.player_knocked_down_signal.connect(reset_stun_length)
	
	if reset_conditions & ResetConditionEnum.ENEMY_KNOCKED_DOWN:
		FightSignals.enemy_knocked_down_signal.connect(reset_stun_length)
		
	if reset_conditions & ResetConditionEnum.BLOCK:
		FightSignals.successful_block_signal.connect(reset_stun_length)
	
	if reset_conditions & ResetConditionEnum.STUN_TIMEOUT:
		stun_timer.timeout.connect(reset_stun_length)
		
	if reset_conditions & ResetConditionEnum.PLAYER_HIT:
		Arena.player_node.health_component.damage_taken_signal.connect(reset_stun_length.unbind(1))



## Constantly checks the conditions to change state.
func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint(): # Doesnt run the check round time function when in the editor; only when in-game
		return
	if state_machine.current_state == self:
		check_if_stun_over()

func enter() -> void: # Blank enter and exit functions that get overridden by each state's own custom enter and exit functions.
	print_rich("[color=orange][b]Enemy Entered State: [/b][/color]", self.name)
	
	AnimationManager.set_animation_1d_blend("idle", 1, self)
	
	FightSignals.enemy_knocked_down_signal.connect(handle_knockdown)
	
	FightSignals.succesful_hit_signal.connect(increase_punch_count)
	
	FightSignals.successful_block_signal.connect(set_stun_over)
	
	health_component.damage_taken_signal.connect(accumulate_damage)
	
	owner.hit_by_star_punch_signal.connect(set_stun_over)
	
	
	
	animation_tree.animation_finished.connect(check_if_stun_over.unbind(1))
	
	
	
	# Resets punch count everytime the enemy enters stun.
	punch_count = 0
	stun_over = false
	target_state = state_machine.interrupted_state
	
	animation_index = 0
	
	match stun_behavior:
		StunBehaviorTypeEnum.FIXED_TIME_DURATION:
			stun_timer.start(stun_duration)
			
			# Increases the length of the stun in terms of pucnhes eeverytime the enemy enters stun state.
		StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES:
			stun_timer.start(stun_duration)
			stun_punch_length = clamp(stun_punch_length + 1, min_stun_length, max_stun_length)
	
	match animation_behavior:
		StunAnimationBehaviorEnum.SEQUENCE_LOOP, StunAnimationBehaviorEnum.SEQUENCE_REPEAT:
			change_stun_animation(custom_animations[animation_index])
			
		StunAnimationBehaviorEnum.RANDOM:
			change_stun_animation(RandomManager.choose_random_element(custom_animations))
			
		StunAnimationBehaviorEnum.NORMAL:
			if custom_stun_animation.is_empty() == true:
				printerr('Custom Stunned animation was left empty. Using "Stunned" as fallback.')
				custom_stun_animation = "stunned"
			
			change_stun_animation(custom_stun_animation)
	
	dizzy_particles.fade_in()


func exit() -> void:
	
	AnimationManager.set_animation_1d_blend("idle", 0, self)
	
	FightSignals.enemy_knocked_down_signal.disconnect(handle_knockdown)
	FightSignals.successful_block_signal.disconnect(set_stun_over)
	FightSignals.succesful_hit_signal.disconnect(increase_punch_count)
	owner.hit_by_star_punch_signal.disconnect(set_stun_over)
	health_component.damage_taken_signal.disconnect(accumulate_damage)
	defense_component.reset_current_animations()
	
	animation_tree.animation_finished.disconnect(check_if_stun_over)
	
	#dizzy.visible = false
#endregion


func handle_knockdown() -> void:
	dizzy_particles.visible = false
	
	dizzy_particles.fade_out()
	
	
	state_machine.interrupted_state.condition_match_change_interrupted_state(EnemyState.StateChangeConditionEnum.AFTER_ENEMY_KNOCKED_DOWN)
	transition_to_knocked_down()
	return

## Adds up the damage taken during this state.
func accumulate_damage(damage_amount : float) -> void:
	damage_taken_so_far += abs(damage_amount)
	#print("damage_taken_so_far: ", damage_taken_so_far)

func set_stun_over() -> void:
	stun_over = true

## Increases the punch count by one everytime the player lands a punch during stun.
func increase_punch_count() -> void:
	
	# Changes the stun behavior after getting hit.
	match animation_behavior:
		StunAnimationBehaviorEnum.SEQUENCE_LOOP:
			change_stun_animation(custom_animations[animation_index])
			animation_index = (animation_index + 1) % custom_animations.size()
			
		StunAnimationBehaviorEnum.SEQUENCE_REPEAT:
			change_stun_animation(custom_animations[animation_index])
			animation_index = max(animation_index, custom_animations.size() - 1)
			
		StunAnimationBehaviorEnum.RANDOM:
			change_stun_animation(RandomManager.choose_random_element(custom_animations))
	
	if stun_behavior == StunBehaviorTypeEnum.FIXED_NUMBER_OF_PUNCHES or stun_behavior == StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES :
		stun_timer.start(stun_duration) # Restarts the stun duration timer.
		
		punch_count = punch_count + 1
		
		if punch_count + 1 == stun_punch_length:
			defense_component.current_hit_animation = "final_hit" # Sets the last hit of the stun to be the final hit animation.
			#print("Final hit in stun coming...")
			
		if punch_count == stun_punch_length:
			
			# Makes the dizzy particles invisible
			dizzy_particles.fade_out()
			
			# Emits the signal that the final stun hit has occured
			FightSignals.final_stun_hit_signal.emit()
			
			# Sets that the stun is over.
			stun_over = true





## Checks if the enemy is in the idle animation and if stun is over so that it can transition out.
func check_if_stun_over() -> void:
	if stun_timer.time_left == 0.0 :
		
		# Makes the dizzy particles invisible
		dizzy_particles.fade_out()
		
		transition_to_target()
		return
		
	await animation_tree.animation_finished
	if stun_over == true:
		
		# Makes the dizzy particles invisible
		dizzy_particles.fade_out()
		
		transition_to_target()
	return

func transition_to_target() -> void:
	if anim_state_machine.get_current_node() == "idle": # Checks to see if the enemy is idle so that it doesn't interrupt a hit, block, or any other animation.
		transition(target_state)

## Resets the [member stun_punch_length] to the [member min_stun_length]
func reset_stun_length() -> void:
	
	# Don't run the function if the stun behavior is NOT set to increasing number of punches.
	if stun_behavior != StunBehaviorTypeEnum.INCREASING_NUMBER_OF_PUNCHES:
		return
	
	# Minus 1 because the enter functions adds 1 to the stun length
	stun_punch_length = clamp(min_stun_length - 1, 0, max_stun_length)

func change_stun_animation(animation : String) -> void:
	animation_tree.tree_root.get_node("idle").get_blend_point_node(1).animation = str(animation)
