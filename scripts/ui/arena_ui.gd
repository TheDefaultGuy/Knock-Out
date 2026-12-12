@icon("res://assets/icons/ArenaUI.svg")
class_name ArenaUI extends Control

const HP_BAR_TWEEN_DURATION_SHORT : float = 0.075
const HP_BAR_TWEEN_DURATION_LONG : float = 0.5
const HP_BAR_TWEEN_DURATION_KNOCKDOWN : float = 1.5

## How long the [member accumulation_timer] waits until depleting the white progress bar.
const ACCUMULATION_WAIT_TIME : float = 1.0

static var accumulation_timer : Timer = null

## The label that displays the player's star amount.
static var star_count_label: Label

## The label that displays the player's stamina.
static var stamina_label: Label

##The label that displays the time left in the round..
static var time_left_label: Label

static var state_label: Label

## The label that displays the player's points.
static var points_label: Label

static var rng_index: Label

static var enemy_front_bar: ProgressBar
static var enemy_back_bar: ProgressBar

static var player_front_bar: ProgressBar
static var player_back_bar: ProgressBar

@onready var ko: Label = %KO

static var player_ko_counter: HBoxContainer
static var enemy_ko_counter: HBoxContainer

static var enemy_damage: Label
static var player_damage: Label
static var attack_multipler_label: Label

func _ready() -> void:
	star_count_label = %StarCountLabel
	stamina_label = %StaminaLabel
	time_left_label = %TimeLeftLabel
	state_label = %StateLabel
	points_label = %PointsLabel
	rng_index = %RNGIndex
	
	enemy_front_bar = %EnemyFrontBar
	enemy_back_bar = %EnemyBackBar
	
	player_front_bar = %PlayerFrontBar
	player_back_bar = %PlayerBackBar
	
	player_ko_counter = %Player
	enemy_ko_counter = %Enemy
	
	enemy_damage =  %EnemyDamage
	player_damage = %PlayerDamage
	attack_multipler_label = %AttackMultiplierLabel
	
	state_label.visible = OS.is_debug_build() and !OS.has_feature("mobile")
	enemy_front_bar.show_percentage = OS.is_debug_build() and !OS.has_feature("mobile")
	player_front_bar.show_percentage = OS.is_debug_build() and !OS.has_feature("mobile")
	enemy_damage.visible = OS.is_debug_build() and !OS.has_feature("mobile")
	player_damage.visible = OS.is_debug_build() and !OS.has_feature("mobile")
	attack_multipler_label.visible = OS.is_debug_build() and !OS.has_feature("mobile")
	rng_index.visible = OS.is_debug_build() and !OS.has_feature("mobile")
	accumulation_timer = TimerCreator.create_timer_and_add_as_child("Acc Timer", true, ACCUMULATION_WAIT_TIME, false, self)
	accumulation_timer.timeout.connect(_on_timer_timeout)


# Called when the node enters the scene tree for the first time.
func connect_signals() -> void:
	
	
	FightSignals.enemy_knocked_down_signal.connect(update_enemy_counters)
	FightSignals.player_knocked_down_signal.connect(update_player_counters)
	
	Arena.player_node.health_component.damage_taken_signal.connect(update_player_damage_label)
	Arena.enemy_node.health_component.damage_taken_signal.connect(update_enemy_damage_label)
	
	update_ui()
	
	player_front_bar.value = Arena.player_node.health_component.hp
	player_back_bar.value = Arena.player_node.health_component.hp
	enemy_front_bar.value = Arena.enemy_node.health_component.hp
	enemy_back_bar.value = Arena.enemy_node.health_component.hp
	
	player_front_bar.max_value = Arena.player_node.health_component.max_hp
	player_back_bar.max_value = Arena.player_node.health_component.max_hp
	enemy_front_bar.max_value = Arena.enemy_node.health_component.max_hp
	enemy_back_bar.max_value = Arena.enemy_node.health_component.max_hp
	
	#Arena.player_node.health_component.health_changed_signal.connect(handle_health_change_player)
	#Arena.enemy_node.health_component.health_changed_signal.connect(handle_health_change_enemy)

func _physics_process(_delta: float) -> void:
	if Arena.enemy_node != null:
		state_label.text = Arena.enemy_node.state_machine.current_state.name

func _on_timer_timeout() -> void:
	# Animates the enemy's white bar after the accumulation timer is over.
	animate_bar(enemy_back_bar, HP_BAR_TWEEN_DURATION_LONG, Arena.enemy_node.health_component.hp)

static func update_player_damage_label(amount : float) -> void:
	player_damage.text = str(snappedf(amount, 0.01))

static func update_enemy_damage_label(amount : float) -> void:
	enemy_damage.text = str(snappedf(amount, 0.01))

static func update_attack_multiplier_label() -> void:
	attack_multipler_label.text = str("x", Arena.player_node.attacking_component.attack_multiplier)

static func handle_health_change_player(hp_value : float) -> void:
	
	if player_front_bar.value < hp_value:
		animate_bar(player_back_bar, HP_BAR_TWEEN_DURATION_SHORT, hp_value)
		await player_front_bar.get_tree().create_timer(0.1).timeout
		animate_bar(player_front_bar, HP_BAR_TWEEN_DURATION_KNOCKDOWN, hp_value)
		return
	# Don't Tween if the it's a knockdown.
	if hp_value == 0.0:
		player_front_bar.value = hp_value
		await player_front_bar.get_tree().create_timer(0.2).timeout
		animate_bar(player_back_bar, HP_BAR_TWEEN_DURATION_LONG, hp_value)
		# Starts the accumulation_timer after storing the HP.
		return
	animate_bar(player_front_bar, HP_BAR_TWEEN_DURATION_SHORT, hp_value)
	await player_front_bar.get_tree().create_timer(0.1).timeout
	animate_bar(player_back_bar, HP_BAR_TWEEN_DURATION_LONG, hp_value)

static func handle_health_change_enemy(hp_value : float) -> void:
	
	# Don't Tween if the it's a knockdown.
	if hp_value == 0.0 or Arena.enemy_node.is_knocked_down == true:
		enemy_front_bar.value = 0.0
		await enemy_front_bar.get_tree().create_timer(0.2).timeout
		animate_bar(enemy_back_bar, 1.0, 0.0)
		return
	
	elif enemy_front_bar.value < hp_value:
		animate_bar(enemy_back_bar, HP_BAR_TWEEN_DURATION_SHORT, hp_value)
		
		await enemy_front_bar.get_tree().create_timer(0.1).timeout
		animate_bar(enemy_front_bar, HP_BAR_TWEEN_DURATION_KNOCKDOWN, hp_value)
		return
	
	
	
	animate_bar(enemy_front_bar, HP_BAR_TWEEN_DURATION_SHORT, hp_value)
	
	# Starts the accumulation_timer after storing the HP.
	accumulation_timer.start()

static func update_ui() -> void:
	
	if star_count_label != null:
		star_count_label.text = str("Stars: ", FightValues.star_count)
	if stamina_label != null:
		stamina_label.text = str("Stamina: ", FightValues.stamina)
	if points_label != null:
		points_label.text = str("Points: ", PointsManager.points)
	if rng_index != null:
		rng_index.text = str(RandomManager.table_index)
	
## Animates the progress bars depleting.
static func animate_bar(bar : ProgressBar, duration : float, hp_value : float) -> void:
	var tween : Tween = bar.owner.create_tween()
	if duration < 0.2:
		tween.tween_property(bar, "value", hp_value , duration).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT)
		return
	tween.tween_property(bar, "value", hp_value , duration).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)

func update_enemy_counters() -> void:
	
	var counters : Array[Node] = enemy_ko_counter.get_children()
	
	counters.reverse()
	
	for child in counters:
		if child.button_pressed == false:
			child.button_pressed = true
			return

func update_player_counters() -> void:
	for child in player_ko_counter.get_children():
		if child.button_pressed == false:
			child.button_pressed = true
			return
