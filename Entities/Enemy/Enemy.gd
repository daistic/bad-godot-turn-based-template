class_name Enemy

extends Node2D

@export var stats: CharacterStats
@export var shield: float = 0.5
@export_range(0.0, 1.0, 0.01) var sleep_probability: float

enum Moves {ATTACK, DEFEND, SLEEP}

var next_move: Moves
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	SignalHub.enemy_ready.emit(self)

func prepare_next_move():
	if rng.randf() < sleep_probability:
		next_move = Moves.SLEEP
	else:
		if rng.randf() <= 0.5:
			next_move = Moves.ATTACK
		else:
			next_move = Moves.DEFEND
