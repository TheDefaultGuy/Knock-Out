@icon("res://assets/icons/IconParkOutlineTransform.svg")
@abstract class_name UnitConverter extends RefCounted
## Used for converting units from metric to imperial and vice-versa.

## Converts inches to centimeters.
static func inches_to_cm(inches : float) -> float:
	return (inches * 2.54)

## Converts centimeters to inches.
static func cm_to_inches(centimeters : float) -> float:
	return (centimeters / 2.54)

## Converts feet to inches.
static func inches_to_ft(inches : float) -> float:
	return (inches / 12.0)

## Converts inches to feet.
static func ft_to_inches(feet : float) -> float:
	return (feet * 12.0)

## Converts kilograms to pounds.
static func kg_to_lbs(kilos : float) -> float:
	return (kilos * 2.2046)
	
## Converts pounds to kilograms.
static func lbs_to_kg(pounds : float) -> float:
	return (pounds / 2.2046)

## Converts kilometers to miles.
static func km_to_miles(kilometers : float) -> float:
	return (kilometers * 0.62137)

## Converts miles to kilometers.
static func miles_to_km(miles : float) -> float:
	return (miles / 0.62137)

## Converts a value given in only inches into the standard readable format of Feet and Inches (6'5")
static func format_inches(inches : float) -> String:
	
	# Converts the inches into feet
	var feet : float = inches_to_ft(inches)
	
	# Grabs the decimals of the feet conversion.
	var decimals : float = feet - floorf(feet)
	
	# Converts the decimals back to inches and removes the decimals to convert it into int.
	var formatted_inches : int = int(ft_to_inches(decimals))
	
	# Makes a string using the values of feet and inches.
	var fomatted_string : String
	
	# If the value of inches is zero, then only give the feet value.
	# Turns 7'0" into just 7'.
	if formatted_inches == 0:
		fomatted_string = str(int(feet)) + "'"
		return fomatted_string
		
	# Makes a string using the values of feet and inches.
	fomatted_string = str(int(feet)) + "'" + str(formatted_inches) +'"'
	
	return fomatted_string
