@icon("res://assets/icons/HugeiconsFireworks.svg")
class_name OneShotEffect extends CPUParticles2D

func _ready() -> void:
	self.one_shot = true
	self.finished.connect( func(): self.queue_free())
	self.emitting = true
