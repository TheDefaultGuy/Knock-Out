@abstract class_name SFXPlayer extends RefCounted
## Abstract class with static functions incharge of playing sound effects.

static var sfx_library : Dictionary[String, AudioStream] = {
	"punch_hit": preload("uid://cvaro8jabddtv"),
	"punch_miss": null,
	"dodge": preload("uid://dprc3kyxjg5n3"),
	"star_awarded": preload("uid://6pfk531417bv"),
	"star_punch": preload("uid://ghulw4avu2eq"),
	"duck": preload("uid://bvei8do7tp40f"),
	"block": preload("uid://iy6ipv2pkmm8"),
	"knockdown": preload("uid://bmdkkm11kix7e"),
	"parry": preload("uid://d2j7ay5j7gx3p"),
	"bell": preload("uid://b0b6pqv2u0uw2"),
	"crowd": preload("uid://b21x6cyk3rtuq"),
	"fight": preload("uid://de1mdt7i82cr4"),
	"hardhit" : preload("uid://dl0bea167qcbf"),
}

func _init() -> void:
	FightSignals.star_awarded_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["star_awarded"], self))
	FightSignals.resume_fighting_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["fight"], self))

## Static function that plays the given sound effect by creating an Audio Stream Player Node,
## playing the sound effect with it, then queue_freeing it once it finishes playing.
static func play_sound_effect(sound_effect : AudioStream, calling_node : Node):
	
	# Creates a new AudioStreamPlayer node
	var sfx_player : AudioStreamPlayer = AudioStreamPlayer.new()
	
	# Sets the stream of the AudioStreamPlayer as the given sound effect
	sfx_player.stream = sound_effect
	
	# Sets the AudioStreamPlayer to be in the "SFX" bus
	sfx_player.bus = &"SFX"
	
	# Sets the process mode to always so that it doesn't get paused when the tree gets paused.
	sfx_player.process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Adds the AudioStreamPlayer as a child of the tree root, so that it's in the SceneTree
	calling_node.get_tree().root.add_child(sfx_player)
	
	# Plays the actual sound effect.
	sfx_player.play()
	
	# Waits until the AudioStreamPlayer is finished playing the sound effect.
	await sfx_player.finished
	
	# Deletes the AudioStreamPlayer after it's done playing the sound effect.
	sfx_player.queue_free()
