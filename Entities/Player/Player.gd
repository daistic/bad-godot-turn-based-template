class_name Player

extends Node2D

@export var stats: CharacterStats

var sword: SwordStats
var shield: ShieldStats

func _ready() -> void:
	SignalHub.emit_player_ready(self)
