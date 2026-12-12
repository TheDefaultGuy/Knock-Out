@abstract class_name FightValues extends RefCounted

## The maximum amount of Knockdowns allowable.
const MAX_KD_COUNT : int = 3

## The maximum amount of stars the player can have.
const MAX_STAR_AMOUNT : int = 3

const MAX_NUMBER_OF_ROUNDS : int = 3

## The number of stars the [Player] currently has.
static var star_count : int = 0 :
	# Clamps the value and emits the signal to update the UI everytime the value is set.
	set(value):
		star_count = clampi(value, 0 , MAX_STAR_AMOUNT) 
		ArenaUI.update_ui()

## The Player's stamina. Drains if they're hit, block, or miss an attack.
static var stamina : int = 10 :
	# Clamps the value and emits the signal to update the UI everytime the value is set.
	set(value):
		stamina = clampi(value, 0 , max_player_stamina)
		ArenaUI.update_ui()
		
		if stamina == 0 : # If stamina reaches 0, emit the no_stamina_signal
			FightSignals.no_stamina_signal.emit()

## The maximum [Player] [member stamina].
static var max_player_stamina : int = 10

#@export_category("KD Counts")
## Number of times the [Player] has been knocked down in the current round.
static var player_kd_count : int = 0 : 
	# Clamps the value and emits the signal to update the UI everytime the value is set.
	set(value):
		print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] Player KD Count: ", player_kd_count)
		
		player_kd_count = clampi(value, 0 , MAX_KD_COUNT)
		if player_kd_count == MAX_KD_COUNT: # Checks for TKO; 3 knockouts
			
			# Sets the winner as the enemy
			KO.winner = KO.WinnerEnum.ENEMY
			
			# Sets the fight as over.
			is_fight_over = true
			
			print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] TKO Player.")

## Number of times the [Enemy] has been knocked down in the current round.
static var enemy_kd_count : int = 0 :
	# Clamps the value and emits the signal to update the UI everytime the value is set.
	set(value):
		
		print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] Enemy KD Count: ", enemy_kd_count)
		
		enemy_kd_count = clampi(value, 0 , MAX_KD_COUNT)
		
		if enemy_kd_count == MAX_KD_COUNT: # Checks for TKO; 3 knockouts
			
			# Sets the winner as the player
			KO.winner = KO.WinnerEnum.PLAYER
			
			# Sets the fight as over.
			is_fight_over = true
			
			print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] TKO Enemy.")

## Which round of the fight it currently is. 1 = 1st round, 2 = 2nd round , 3 = 3rd round.
static var round_idx : int = 1 :
	set(value):
		round_idx = clampi(value, 1, MAX_NUMBER_OF_ROUNDS)
		

#endregion

#region Stored variables
## Whether the [Player] has finished any animation and are ready to fight.
## This is used so that even if the [Player] and [Enemy] have different animation lengths, they get synchronized and can start fighting at the same time.
static var player_ready_status : bool = false :
	set(value):
		if value == true and player_ready_status != value:
			player_ready_status = value
			start_the_fight()
			return
		player_ready_status = value

## Whether the [Enemy] has finished any animation and are ready to fight.
## This is used so that even if the [Player] and [Enemy] have different animation lengths, they get synchronized and can start fighting at the same time.
static var enemy_ready_status : bool = false :
	set(value):
		if value == true and enemy_ready_status != value:
			enemy_ready_status = value
			start_the_fight()
			return
		enemy_ready_status = value

## Keeps track of whether the fight is over.
static var is_fight_over : bool = false

## The number of stars the [Player] used in their star punch.
## Used by the [AttackingComponent] to calculate the damage of the star punch and by the [InstantKDComponent] to validate if it was a KO.
static var stars_used : int = 0

## Keeps track of the amount of star punches the [Player] has used.
## Used mainly by the [InstantKDComponent].
static var star_punches_landed : int = 0

#endregion

func _ready() -> void:
	stars_used = 0
	star_punches_landed = 0
	
	if OS.is_debug_build() == false:
		star_count = 0
	elif OS.is_debug_build() == true:
		star_count = 3
		
	reset_ko_count()
	set_stamina()

## Increases [member enemy_kd_count] by 1.
static func increase_enemy_kd_count() -> void:
	enemy_kd_count += 1
	return

## Increases [member player_kd_count] by 1.
static func increase_player_kd_count() -> void:
	player_kd_count += 1
	return

## Sets both [member enemy_kd_count] and [member player_kd_count] back to Zero.
static func reset_ko_count() -> void:
	enemy_kd_count = 0
	player_kd_count = 0
	return

## Adds a star to the player's [member star_count] and emits [signal star_awarded_signal].
static func award_star() -> void:
	print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] The player was awarded a star ⭐")
	star_count += 1
	FightSignals.star_awarded_signal.emit()
	
	stars_used = 0
	return

## Resets the player's [member star_count] back to zero after using them.
static func use_stars() -> void:
	print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] The player used ", star_count, " stars")

	stars_used = star_count
	star_count = 0
	return

## Lowers the players [member stamina] by 1 each time it's called.
static func lower_stamina() -> void:
	#print("Fight Values Lowering stamina...")
	stamina -= 1

## Resets the player's [member stamina] to the [member max_player_stamina]
static func set_stamina() -> void: 
	stamina = max_player_stamina

## It checks if both [member enemy_ready_status] and [member player_ready_status] are true first.
## Emits the [signal resume_fighting_signal] for both fighters to resume fighting and resets their fighting status.
static func start_the_fight() -> void: 
	print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] Fighter Ready Signal Emitted.")
	
	if enemy_ready_status and player_ready_status == true:
		FightSignals.resume_fighting_signal.emit()
		print_rich("[color=#6EDDB8][b]◉ Fight Values[/b][/color] Both fighters ready to fight.")
		enemy_ready_status = false
		player_ready_status = false

static func reset_everything() -> void:
	reset_ko_count()
	set_stamina()
	star_count = 0
	PointsManager.points = 0
	RandomManager.table_index = 0
	RandomManager.generate_new_rng_table()
