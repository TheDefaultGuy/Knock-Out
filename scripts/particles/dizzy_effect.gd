extends CPUParticles2D

@onready var dizzy_player: AnimationPlayer = %DizzyPlayer

func _ready() -> void:
	visible = false
	emitting = true

func fade_out() -> void:
	
	# Avoids playing the animation twice.
	if visible == false:
		return
		
	dizzy_player.play("fade_out")

func fade_in() -> void:
	# Avoids playing the animation twice.
	if visible == true:
		return
		
	dizzy_player.play("fade_in")
