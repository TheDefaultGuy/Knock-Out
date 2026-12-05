@icon("res://assets/icons/MdiSwordCross.svg")

class_name AttackingComponent extends Node
## This component is responsible for performing the attacks.
##
## It's used by the attack animations in the Move Set Animation Player and interacts with the [DefenseComponent].
## Basically, they talk with each other. The attack component gives the [DefenseComponent] all of the data of the attack.
## The range it covers, the height it covers, the amount of damage and the punch direction.
## The defense then checks against the defense variables it has and returns whether or not the attack landed.

signal attack_multiplier_changed_signal

## Multiplier for the attack's damage. mainly used by the [Player].
@export_custom(PROPERTY_HINT_NONE, "suffix:x") var attack_multiplier : float = 1.0:
	set(value):
		
		if attack_multiplier != value:
			attack_multiplier = snappedf(value, 0.01)
			
			if OS.is_debug_build() == true:
				print_rich("[color=red][b]⚔️ Attacking Multiplier: [/b][/color] Attack multiplier: ", attack_multiplier)
				if owner is Player:
					attack_multiplier_changed_signal.emit()


## Curve used to extrapolate the damage bonus over time after a parry has been performed.
@export var parry_damage_curve : Curve

## How long the parry attack bonus lasts for in seconds.
## This is used for the input of the [member parry_damage_curve].
@export_custom(PROPERTY_HINT_NONE, "suffix:s") var parry_bonus_duration : float = 2.0

## How long the attack flash lasts for in seconds.
var enemy_flash_duration : float = 0.25

## The timer used to determine if a block is a regular block or a parry.
var parry_attack_timer : Timer = null

@onready var animation_tree: AnimationTree = %AnimationTree

@onready var animated_sprite_2d: AnimatedSprite2D = %AnimatedSprite2D

@onready var defense_component: DefenseComponent = %DefenseComponent


func _ready() -> void:
	parry_attack_timer = TimerCreator.create_timer_and_add_as_child("Parry Attack Timer", true, parry_bonus_duration, false, self)
	defense_component.player_parried_signal.connect(parry_damage_bonus)

func _physics_process(_delta: float) -> void:
	if parry_attack_timer.is_stopped() == false and owner is Player:
		if parry_damage_curve != null:
			attack_multiplier = parry_damage_curve.sample(1 - (parry_attack_timer.time_left / parry_attack_timer.wait_time))

## Function that is called by the attack animations.
## It calls functions in the opposing fighter's [DefenseComponent], giving it the attacks variables as input.
## Which the attack covers, the dodge range, how much damage it does, etc...
## The defense compomnent then checks if the attack is successful and returns the result to the [AttackingComponent].
func send_attack_call(punch_height : int, punch_range : int, attack_damage : float, punch_direction : int):
	if Arena.enemy_node == null or Arena.player_node == null:
		printerr("Attacking Component: No enemy node or no player node assigned in global.")
		return false
	
	match owner:
		Arena.enemy_node: # Checks wether the one attacking, the parent of this component, is the player or enemy.
			punch(Arena.player_node, punch_height, punch_range, attack_damage, punch_direction)
			return
			
		Arena.player_node:
			punch(Arena.enemy_node, punch_height, punch_range, attack_damage, punch_direction)
			return
			
		_:
			printerr("Attacking Component: ", owner.name, " is neither the player or the assigned enemy in global.")
			return 

## The function that directly communicates with the [DefenseComponent].
func punch(input_node : Node2D, punch_height : int, punch_range : int, attack_damage : float, punch_direction : int) -> bool:
	if input_node.defense_component == null: # Checks to see if the enemy has a defense component.
		printerr("Attacking Component: Target node has no defense component.")
		return false
		
	if input_node.defense_component.has_method("check_defense") == false:
		printerr("Attacking Component: Targetted node's defense component doesn't have the function that's being called.")
		return false # Checks to see if the defense component has that function
		
	# If it was a star punch, change the attack damage to reflect the amount of star punches used.
	if owner is Player and owner.anim_state_machine.get_current_node().contains("star") == true: 
		attack_damage = calculate_star_punch_damage(attack_damage)
		
	else:
		
		# Multiplies attack damage by the attack multiplier
		attack_damage *= attack_multiplier
	
	# Stores the response given by the defense component about whether or not the hit was succesful
	var defense_response : bool = await input_node.defense_component.check_defense(punch_height, punch_range, attack_damage, punch_direction)
	
	match defense_response: 
		true: # Hit landed/was successful
			if owner.anim_state_machine.get_current_node().contains("star") == true: # Checks if it was a star punch animation.
				FightSignals.star_punches_landed += 1  # If it was a star punch and the hit was true, then increase the star punch landed variable
				
				if owner is Player: # Adds points for landing a Star punch
					PointsManager.points += PointsManager.STAR_PUNCH * FightValues.stars_used # Multiplied by the amount of stars used.
					
			if owner is Player: # Checks to see if the attacker is the player.
				
				# Resets the number of stars used back to zero
				FightValues.stars_used = 0
				
				# Adds points for landing a regular punch
				PointsManager.points += PointsManager.REGULAR_PUNCH
			
			FightSignals.succesful_hit_signal.emit() 
			SFXPlayer.play_sound_effect(SFXPlayer.sfx_library["punch_hit"], self.owner)
			return defense_response
		
		false: # Punch missed or was blocked.
			if owner is Player: # Checks to see if the attacker is the player.
				
				# If the player missed an attack, lower their stamina.
				FightValues.lower_stamina()
				
				# Resets the number of stars used back to zero
				FightValues.stars_used = 0
				
			return defense_response
			
		_: # Fallback
			return false 

## Function called by the attack animations that does the flash effect right before an attack.
func attack_flash() -> void:
	if owner is Enemy:
		# Makes the shader visible.
		animated_sprite_2d.material.set_shader_parameter("Visible", true)
		
		# Waits a moment.
		await get_tree().create_timer(enemy_flash_duration).timeout
		
		# Makes the shader no lnger visible.
		animated_sprite_2d.material.set_shader_parameter("Visible", false)
		return
	push_warning("Player cannot do attack flash, only enemies.")

## Starts the [member parry_attack_timer] so that the player
## can have the damage bonus after parrying.
func parry_damage_bonus() -> void:
	parry_attack_timer.start()

## This is the equation used for calculating star punch damage in relation to the amount of stars used.
##
## @tutorial: https://www.desmos.com/calculator/ck5t9wejr0
## Basically, it's not a linear equation, its slightly exponential.
## That way, the first star doesn't have the same weight as the 3rd star, and the more the player holds on to the stars, the more damage they can do.
func calculate_star_punch_damage(attack_damage: float) -> float:
	return snappedf(attack_damage * ( (float(FightValues.stars_used) + 1.0) ** 2.0 / 4.0), 5.0)
