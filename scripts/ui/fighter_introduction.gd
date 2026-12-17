extends Control

@onready var circuit_label: Label = %CircuitLabel
@onready var fighter_name: Label = %FighterName
@onready var fighter_origin: Label = %FighterOrigin
@onready var fighter_age: Label = %FighterAge
@onready var fighter_weight: Label = %FighterWeight
@onready var fighter_record: Label = %FighterRecord
@onready var fighter_portrait: TextureRect = %FighterPortrait
@onready var fighter_height: Label = %FighterHeight

var fighter_info : FighterInfo

var fighter_scene : PackedScene

func load_fighter_info(input : PackedScene) -> void:
	
	# Instantiates the fighter if it's a packed scene.
	var instantiated_fighter : Node = input.instantiate()
	
	# Checks if it's not an enemy.
	if instantiated_fighter is not Enemy:
		printerr("Fighter introduction scene: Packed scene must be an Enemy Fighter.")
		return
	
	# Grabs the fighter info of the intantiated scene.
	fighter_info = instantiated_fighter.fighter_info
	
	fighter_scene = input

func _ready() -> void:
	fighter_name.text = str(fighter_info.fighter_name)
	fighter_origin.text = str(fighter_info.origin)
	fighter_age.text = str(fighter_info.age)
	fighter_weight.text = str(fighter_info.fighter_weight) + " lbs"
	fighter_record.text = str(fighter_info.wins) + "-" + str(fighter_info.losses)
	fighter_portrait.texture = fighter_info.fighter_portrait
	fighter_height.text = str(UnitConverter.format_inches(fighter_info.fighter_height))
	return


func _on_fight_button_pressed() -> void:
	SceneChanger.change_to_arena(fighter_scene, self, false)
	pass # Replace with function body.
