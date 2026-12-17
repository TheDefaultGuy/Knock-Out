@abstract class_name SceneChanger extends RefCounted
## Class that helps out with scene transitions.

const ARENA_SCENE = preload("uid://b2o12w57mpc12")
const FADE_TRANSITION = preload("uid://dn4xvjaal87r7")
const CHARACTER_SELECTION_MENU = preload("uid://bvyokq5qbudmq")


## Changes the current scene.
static func change_scene(target_scene : PackedScene, calling_node : Node) -> void:
	
	# Instantiates the packed scene into a node.
	var target_node : Node = target_scene.instantiate()
	
	# Unpauses the scene tree if it was paused
	if calling_node.get_tree().paused == true:
		calling_node.get_tree().paused = false
	
	# Changes the scene to the target node
	calling_node.get_tree().change_scene_to_node(target_node)
	
	# Deletes the node that called in the first place.
	calling_node.queue_free()

## Changes the current scene.
static func change_to_main_menu(calling_node : Node) -> void:
	
	# Instantiates the packed scene into a node.
	var target_node : Node = CHARACTER_SELECTION_MENU.instantiate()
	
	# Unpauses the scene tree if it was paused
	if calling_node.get_tree().paused == true:
		calling_node.get_tree().paused = false
	
	# Changes the scene to the target node
	calling_node.get_tree().change_scene_to_node(target_node)
	
	# Deletes the node that called in the first place.
	calling_node.queue_free()


## Changes the current scene to the arena.
static func change_to_arena(fighter_scene : PackedScene, calling_node : Node, demo_playback : bool) -> void:
	
	var arena : Arena = ARENA_SCENE.instantiate()
	arena.enemy_scene = fighter_scene
	
	# Unpauses the scene tree if it was paused
	if calling_node.get_tree().paused == true:
		calling_node.get_tree().paused = false
	
	# Changes the scene to the target node
	calling_node.get_tree().change_scene_to_node(arena)
	
	# Deletes the node that called in the first place.
	calling_node.queue_free()
	
	if demo_playback == true:
		DemoVCR.status = DemoVCR.RECORD_STATUS_ENUM.PLAYBACK

## Changes the current scene to the fighter introduction scene.
static func change_to_fighter_intro(fighter_scene : PackedScene, calling_node : Node) -> void:
	
	var fighter_intro : Node = load("uid://8nogu2lm8ny6").instantiate()
	
	fighter_intro.load_fighter_info(fighter_scene)
	
	
	
	# Unpauses the scene tree if it was paused
	if calling_node.get_tree().paused == true:
		calling_node.get_tree().paused = false
	
	# Changes the scene to the target node
	calling_node.get_tree().change_scene_to_node(fighter_intro)
	
	
	
	# Deletes the node that called in the first place.
	calling_node.queue_free()
