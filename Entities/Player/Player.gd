class_name Player

extends Node2D

@onready var health_bar: TextureProgressBar = $HealthBar
@onready var number_label: Label = $HealthBar/NumberLabel

@export var stats: CharacterStats

func _ready() -> void:
	stats.health = stats.max_health
	setup_health_bar()
	
	SignalHub.emit_player_ready(self)

func setup_health_bar() -> void:
	health_bar.min_value = 0.0
	health_bar.max_value = stats.max_health
	health_bar.value = stats.health
	
	update_health_bar()

func update_health_bar() -> void:
	health_bar.value = stats.health
	number_label.text = "%.1f/%.1f" % [stats.health, stats.max_health]
