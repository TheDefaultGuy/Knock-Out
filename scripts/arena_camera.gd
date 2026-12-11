extends Camera2D

## Ripped from Mostly Mad Productions: https://youtu.be/pG4KGyxQp40?si=jkirXQr9UHQvm2-n

const LERP_WEIGHT : float = 10.5

## The frequency for the [member noise]
const NOISE_FREQUENCY : float = 2.0

## Stores the intensity of the camera shake.
## The higher the value, the more the camera shakes
var shake_intensity : float = 0.0

## Stores how long the screen shake is.
var active_shake_time : float = 0.0

## The rate at which the screen shake decays back to zero.
## The higher the value, the faster it decays.
var shake_decay : float = 5.0

## Stores how long the shake has been going on for.
## Used to grab values from [member noise]
var elapsed_time : float = 0.0

## Dictates how fast [member elapsed_time] ticks. It's multiplied by [param delta]
var shake_time_speed : float = 20.0

## The noise used to create the camera shake.
var noise : FastNoiseLite = FastNoiseLite.new()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	FightSignals.final_stun_hit_signal.connect(shake_screen.bind(3.0, 0.3))
	FightSignals.shake_screen_signal.connect(shake_screen.bind(3.0, 0.3))
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	
	# Checks if the screen shake has completed.
	if active_shake_time > 0.0:
		
		# Sets the elapsed time.
		elapsed_time += delta * shake_time_speed
		
		# Decreases active_shake_time by the delta to keep track of how long the shake has left.
		active_shake_time -= delta
		
		# Offsets the camera by the values grabbed from the noise.
		self.offset = Vector2(
		noise.get_noise_2d(elapsed_time, 0.0) * shake_intensity,
		noise.get_noise_2d(0.0, elapsed_time) * shake_intensity
		)
		
		# Reduces shake intensity by the shake decay rate. 
		# Uses max to make sure it doesn't go into the negatives.
		shake_intensity = max(shake_intensity - (shake_decay * delta), 0.0)
		return
		
	else:
		# Once shake is done, then lerp back to camera's normal position.
		self.offset = lerp(self.offset, Vector2.ZERO, (LERP_WEIGHT * delta))
		return

func shake_screen(intensity : float, time : float) -> void:
	randomize()
	noise.seed= randi()
	noise.frequency = NOISE_FREQUENCY
	
	# Sets the built-in variables as the ones given to this function.
	shake_intensity = intensity
	active_shake_time = time
	elapsed_time = 0.0
