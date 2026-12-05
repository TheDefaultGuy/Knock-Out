@icon("res://assets/icons/FamiconsSparklesSharp.svg")
class_name ParticleEffectComponent extends Node

const IMPACT_EFFECT = preload("uid://mbb7yyvjhw12")
const STAR_GAINED_EFFECT = preload("uid://cy6v7tumxs4f8")

@export var show_particles : bool = true

func _ready() -> void:
	if show_particles == true:
		#FightSignals.succesful_hit_signal.connect(new_effect.bind(IMPACT_EFFECT))
		FightSignals.star_awarded_signal.connect(new_effect.bind(STAR_GAINED_EFFECT))
		

func new_effect(effect_scene : PackedScene) -> void:
	var effect = effect_scene.instantiate()
	if effect.texture is AnimatedTexture:
		effect.texture.pause = false
		effect.texture.current_frame = 0
	Arena.enemy_node.animated_sprite_2d.add_child(effect)
