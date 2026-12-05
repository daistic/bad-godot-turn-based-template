class_name Enemy

extends Node2D

@onready var health_bar: TextureProgressBar = $HealthBar
@onready var number_label: Label = $HealthBar/NumberLabel
@onready var next_move_icon: TextureRect = $VBoxContainer/NextMoveIcon

@export var stats: CharacterStats
@export var shield: float = 0.5
@export_range(0.0, 1.0, 0.01) var sleep_probability: float
@export var attack_icon: CompressedTexture2D
@export var shield_icon: CompressedTexture2D
@export var sleep_icon: CompressedTexture2D

enum Moves {ATTACK, DEFEND, SLEEP}

var next_move: Moves
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var current_health: float

func _ready() -> void:
	current_health = stats.max_health
	setup_health_bar()
	
	SignalHub.enemy_ready.emit(self)

func prepare_next_move():
	if rng.randf() < sleep_probability:
		next_move = Moves.SLEEP
	else:
		if rng.randf() <= 0.5:
			next_move = Moves.ATTACK
		else:
			next_move = Moves.DEFEND
	
	change_next_move_icon()

func change_next_move_icon() -> void:
	if next_move == Moves.ATTACK:
		next_move_icon.texture = attack_icon
	elif next_move == Moves.DEFEND:
		next_move_icon.texture = shield_icon
	elif next_move == Moves.SLEEP:
		next_move_icon.texture = sleep_icon

func setup_health_bar() -> void:
	health_bar.min_value = 0.0
	health_bar.max_value = stats.max_health
	health_bar.value = current_health
	
	update_health_bar()

func update_health_bar() -> void:
	health_bar.value = current_health
	number_label.text = "%.1f/%.1f" % [current_health, stats.max_health]
