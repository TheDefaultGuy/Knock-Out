@icon("res://assets/icons/RiMovie2Line.svg")

class_name CutSceneState extends State

## This is the state where the enemy and/or player are in during cutscenes (Beginning and end of the fight.)
##
## This state is required and used by both the player and enemies

@export var skip_cutscene : bool = false

@export var next_state : State

func _ready() -> void:
	if next_state == null and state_machine.initial_state == self:
		push_error(owner.name, " CutScene State: next state not set")
		
	skip_cutscene = OS.is_debug_build() and !OS.has_feature("mobile")

func enter() -> void:
	print_rich("[color=yellow][b]", owner.name," Entered State: [/b][/color]", self.name)
	
	FightSignals.resume_fighting_signal.connect(transition.bind(next_state))
	
	animation_tree.animation_finished.connect(check_finished_animation)
	
	FightValues.player_ready_status = true
	#FightValues.enemy_ready_status = false
	
	play_intro()

func exit() -> void:
	FightSignals.resume_fighting_signal.disconnect(transition)
	#FightSignals.start_intro_animation_signal.disconnect(play_intro)
	animation_tree.animation_finished.disconnect(check_finished_animation)

func check_finished_animation(animation : String) -> void:
	
	if animation == "intro":
		if owner is Enemy:
			FightValues.enemy_ready_status = true
			
		#elif owner is Player:
			#FightValues.player_ready_status = true
			


func play_intro() -> void:
	print('play intro')
	if owner is Enemy:
		print("ENEMY")
		#Dialogic.start("nick_test")
		#await Dialogic.timeline_ended
		if skip_cutscene == true:
			print("SKIP")
			await get_tree().create_timer(0.4).timeout
			FightValues.enemy_ready_status = true
			return
		
		anim_state_machine.travel("intro")
