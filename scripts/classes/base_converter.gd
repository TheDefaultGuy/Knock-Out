@icon("res://assets/icons/UixBase64.svg")

@abstract class_name BaseConverter extends RefCounted

const ALPHABET : String = "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz+/"

## Converts a given integer to a string in base 64
static func int_to_base64(num: int) -> String:
	if num == 0:
		return "0"
	var result := ""
	while num > 0:
		result = ALPHABET[num % ALPHABET.length()] + result
		num /= ALPHABET.length()
	return result

static func base64_to_int(number: String) -> int:
	var result = 0
	var power = 0

	# Convert from right to left
	for digit in number.reverse():
		
		var value = ALPHABET.find(digit)
			
		if value >= ALPHABET.length():
			push_error("Invalid digit for given base")
			return 0
			
		result += value * pow(ALPHABET.length(), power)
		power += 1
		
	return result
