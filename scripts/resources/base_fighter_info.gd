@icon("res://assets/icons/TdesignPersonalInformationFilled.svg")
@tool
## This is the base fighter info resource
##
## It stores information about the boxer,
## such as their name, height, weight, place of origin, profile picture, etc..
class_name FighterInfo extends Resource

@export_category("Fighter's Identity")
## The [Fighter]'s name.
@export var fighter_name : String

@export_multiline() var fighter_desc : String

@export var fighter_portrait : CompressedTexture2D

@export var pre_fight_dialogue : StringName

@export_category("Physical Specifications")
## The [Fighter]'s height in inches (in).
@export_custom(PROPERTY_HINT_NONE, "suffix:in") var fighter_height : int

## The [Fighter]'s weight in pounds (lbs).
@export_custom(PROPERTY_HINT_NONE, "suffix:lbs") var fighter_weight : int

## How old the [Fighter] is in years.
@export_custom(PROPERTY_HINT_NONE, "suffix:years") var age : int

## The country of origin of the [Fighter].
@export var origin : String

@export_category("Boxing Record")

## How many wins the [Fighter] has had in their career.
@export_range(0, 99, 1) var wins : int

## How many losses the [Fighter] has had in their career.
@export_range(0, 99, 1) var losses : int

## How many wins have been by knockout.
@export_range(0, 99, 1) var knockouts : int :
	set(value):
		knockouts = clampi(value, 0, wins)

## The total number of fights the [Fighter] has had in their career.
@export_custom(PROPERTY_HINT_NONE, "", PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_READ_ONLY) var total_matches : int :
	get: # Every time this value is called for/read, it'll always be the number of wins and losses.
		return abs(wins) + abs(losses)
