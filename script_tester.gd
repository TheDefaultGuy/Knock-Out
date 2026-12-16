@tool
class_name FunctionTester extends EditorScript
## Can use this to test out functions by calling them and going to File -> Run.

func _run() -> void:
	print("Test result: ", UnitConverter.format_inches(84.0))
