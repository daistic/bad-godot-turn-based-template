class_name Player

extends Node2D

@onready var health_bar: TextureProgressBar = $HealthBar
@onready var number_label: Label = $HealthBar/NumberLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@export var stats: CharacterStats

var current_health: float

func _ready() -> void:
	current_health = stats.max_health
	setup_health_bar()
	animation_player.play("Player_Animation")
	
	SignalHub.emit_player_ready(self)

func setup_health_bar() -> void:
	health_bar.min_value = 0.0
	health_bar.max_value = stats.max_health
	health_bar.value = current_health
	
	update_health_bar()

func update_health_bar() -> void:
	health_bar.value = current_health
	number_label.text = "%.1f/%.1f" % [current_health, stats.max_health]
