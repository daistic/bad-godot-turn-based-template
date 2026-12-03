class_name Enemy

extends Node2D

@export var stats: CharacterStats

func _ready() -> void:
	SignalHub.enemy_ready.emit(self)
