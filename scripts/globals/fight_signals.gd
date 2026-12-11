extends Node
#region Signals

@warning_ignore("unused_signal")
signal pause_game_signal

## Signal emitted when the [Player] is awarded a star punch.
@warning_ignore("unused_signal")
signal star_awarded_signal

## Signal emitted when the [Player] no longer has [member stamina] so that they can transition to the [TiredState].
@warning_ignore("unused_signal")
signal no_stamina_signal 


## Signal emitted by the [HealthComponent] when the [Player] [member HealthComponent.hp] value drops to 0 and they enter [PlayerKnockedDown] state.
@warning_ignore("unused_signal")
signal player_knocked_down_signal

## Signal emitted by the [HealthComponent] when the [Enemy] [member HealthComponent.hp] value drops to 0 and they enter [EnemyKnockedDown] state.
@warning_ignore("unused_signal")
signal enemy_knocked_down_signal

## Signal emitted when the [Player] or [Enemy] successfully gets back up after being knocked down.
@warning_ignore("unused_signal")
signal fighter_got_up_signal 

## Signal emitted when the [Player] or [Enemy] finishes the spectating animation so that the other one can start to get up.
@warning_ignore("unused_signal")
signal fighter_can_start_getup_signal 

## Signal emitted when either the [Player] or [Enemy] succesfully land a hit.
@warning_ignore("unused_signal")
signal succesful_hit_signal 

## Signal emitted when either the [Player] or [Enemy] succesfully blocked.
@warning_ignore("unused_signal")
signal successful_block_signal 

## Signal emitted when it's time to resume/start fighting.
@warning_ignore("unused_signal")
signal resume_fighting_signal 

## Signal emitted to pause the KO Count.
## Only used by [Enemy] during [EnemyKnockedDown] along with [FightLogicComponent]
@warning_ignore("unused_signal")
signal pause_ko_count_signal

## Signal emitted when a [Fighter] finished the Knockdown animation and is time to get up.
@warning_ignore("unused_signal")
signal start_ko_count_signal 

## Signal emitted when a [Fighter] fails to get up before 10 or is TKO'd. Means the fight is over and gameplay is over.
@warning_ignore("unused_signal")
signal fight_is_over_signal

## Signal emitted by [StunState] when it's the last hit of Stun.
## Used by [InputComponent] to temporarily disable attacks to avoid unnecessary punches after stun is over.
@warning_ignore("unused_signal")
signal final_stun_hit_signal

## Signal emitted by the [Player] when they dodge.
## Mainly used by [Reactionary] State to read the player's dodge.
@warning_ignore("unused_signal")
signal player_dodged_signal(direction)

@warning_ignore("unused_signal")
signal go_to_results_screen_signal

@warning_ignore("unused_signal")
signal shake_screen_signal
#endregion
