@abstract class_name SFXPlayer extends RefCounted
## Abstract class with static functions incharge of playing sound effects.

static var sfx_library : Dictionary[String, AudioStream] = {
	"punch_hit": preload("uid://dnox3r77tood5"),
	"punch_miss": null,
	"dodge": preload("uid://oo3wi4pl23r1"),
	"star_awarded": preload("uid://kgf1pvppaqr3"),
	#"star_punch": preload("uid://ghulw4avu2eq"),
	"duck": preload("uid://bvei8do7tp40f"),
	"block": preload("uid://hvfh1s7vq1rb"),
	"knockdown": preload("uid://b24p04i2cfh5l"),
	"parry": preload("uid://rssany5jp5ix"),
	"bell": preload("uid://b0b6pqv2u0uw2"),
	#"crowd": preload("uid://b21x6cyk3rtuq"),
	"fight": preload("uid://de1mdt7i82cr4"),
	"hardhit" : preload("uid://dyfm20ushinnj"),
	"hard_hit" : preload("uid://das0fj65x7bfv"),
}
#
#func _init() -> void:
#	FightSignals.star_awarded_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["star_awarded"], self))
#	FightSignals.resume_fighting_signal.connect(SFXPlayer.play_sound_effect.bind(SFXPlayer.sfx_library["fight"], self))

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
