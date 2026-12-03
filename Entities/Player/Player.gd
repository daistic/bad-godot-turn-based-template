class_name Player

extends Node2D

@export var stats: CharacterStats

func _ready() -> void:
	SignalHub.emit_player_ready(self)
