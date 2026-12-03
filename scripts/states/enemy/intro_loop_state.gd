@tool
@icon("res://assets/icons/IntroLoop.svg")
class_name LoopingCharge extends EnemyState

## In this state, the enemy will first perform an intro animation,
## and then loop another animation or a series of animations over and over until either they or the player are knocked down.
## This should be used to recreate attacks like Bald Bull's Bull Charge.[br]
##
## This is a template [EnemyState] used by [Enemy] boxers.
## To add it as a [State], add it as a child node to the [StateMachine] node in the enemy's scene.
## Then, tweak the exported variables to set it up how you'd like.
## DO NOT change anything in the actual .gd file, since it'll mess up compatibility.

## The animation that plays when entering the state for the first time.
@export_placeholder("Don't include the library") var intro_animation : String = "loop_intro"

## The idle animation that loops until the [member attack_animation] is played.
@export_placeholder("Don't include the library") var idle_loop_animation : String = "idle_loop"

## The animation played after [member attack_animation], where the enemy goes back to [member idle_loop_animation]
@export_placeholder("Don't include the library") var restart_animation : String = "restart"

## The actual attacking animation that the [Player] can counter punch to Knockdown the [Enemy].
@export_placeholder("Don't include the library") var attack_animation : String = "attack"

func _ready() -> void:
	check_for_attack_and_append(attack_animation)
	
	additional_animations_to_add = [ # Adds these animations to the additional_animations_to_add Array so that they can be added to the animation tree
		intro_animation,
		idle_loop_animation,
		restart_animation,
		]
	
	super() # Runs the Base EnemyState _ready() function after running this code.

func enter() -> void:
	# Waits until the enemy is in the idle animation before playing the first attack animation.
	if anim_state_machine.get_current_node() not in ["idle", "RESET", "hub_node"]:
		await animation_tree.animation_finished
		
	AnimationManager.force_play_animation(intro_animation, self)
	
	animation_tree.animation_finished.connect(check_animation)
	
	super()

func exit() -> void:
	animation_tree.animation_finished.disconnect(check_animation)
	super()

func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint(): # Doesnt run the check round time function when in the editor; only when in-game
		return
	if state_machine.current_state == self:
		check_all_assigned_conditions() # Runs all of the check condition functions that apply to this state.

func check_animation(animation_name : String) -> void:

	match ArrayStringFormatter.remove_animation_library_preffix(animation_name):
		intro_animation:
			anim_state_machine.travel(idle_loop_animation)
			print_rich(str("[color=orange]",self.name,"[/color]:  Traveling to: ", idle_loop_animation))
			return
			
		attack_animation:
			if Global.player_node.is_knocked_down != true or Global.enemy_node.is_knocked_down != true:
				print_rich(str("[color=orange]",self.name,"[/color]:  Traveling to: ", restart_animation))
				anim_state_machine.travel(restart_animation)
				return
				
		restart_animation:
			anim_state_machine.travel(idle_loop_animation)
			print_rich(str("[color=orange]",self.name,"[/color]:  Traveling to: ", idle_loop_animation))
			return
			

func override_conditions_and_state_parameters() -> void:
	state_type = StateTypeEnum.SIMPLE
	attack_timer_required  = true
	
	block_behavior = BlockBehaviorEnum.NOT_APPLICABLE
	
	moveset_type = MovesetTypeEnum.PREDETERMINED_ORDER
	
	override_idle_animation = false
	
	moveset_array = [attack_animation]
	
	# Given the nature of this state, these 2 conditions MUST ALWAYS be set and have a target state to transition to.
	primary_condition = StateChangeConditionEnum.AFTER_PLAYER_KNOCKED_DOWN
	secondary_condition = StateChangeConditionEnum.AFTER_ENEMY_KNOCKED_DOWN
	tertiary_condition = StateChangeConditionEnum.DO_NOT_CHANGE
	
	if primary_target_state == null and secondary_target_state != null:
		primary_target_state = secondary_target_state
		push_warning(self.name, " Primary target state wasn't set, but used the secondary target state as a fallback.")
	if secondary_target_state == null and primary_target_state != null:
		secondary_target_state = primary_target_state
		push_warning(self.name, " Secondary target state wasn't set, but used the primary target state as a fallback.")
		
## Sets the required conditions as Read Only so that they can't be changed.
func _validate_property(property : Dictionary) -> void:
	if property.name == "primary_condition" :
		property.usage |= PROPERTY_USAGE_READ_ONLY
	if property.name == "secondary_condition" :
		property.usage |= PROPERTY_USAGE_READ_ONLY
	if property.name == "tertiary_condition" :
		property.usage |= PROPERTY_USAGE_READ_ONLY
	if property.name == "block_behavior" :
		property.usage |= PROPERTY_USAGE_READ_ONLY
	if property.name == "counter_attack" :
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "moveset_type" :
		property.usage |= PROPERTY_USAGE_READ_ONLY
	if property.name == "moveset_array" :
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "defense_behavior" :
		property.usage |= PROPERTY_USAGE_READ_ONLY
	super(property) # Calls the base EnemyState function right after.
	
	if property.name == "custom_idle_animation":
		property.usage = PROPERTY_USAGE_NONE
	if property.name == "override_idle_animation":
		property.usage |= PROPERTY_USAGE_READ_ONLY
