class_name Player

extends Node2D

@onready var health_bar: TextureProgressBar = $HealthBar
@onready var number_label: Label = $HealthBar/NumberLabel
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var slash_animation: AnimatedSprite2D = $SlashAnimation
@onready var block_animation: AnimatedSprite2D = $BlockAnimation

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

func play_slash_animation() -> void:
	slash_animation.show()
	slash_animation.play("slashed")

func play_block_animation() -> void:
	block_animation.show()
	block_animation.play("block")

func _on_slash_animation_animation_finished() -> void:
	slash_animation.hide()

func _on_block_animation_animation_finished() -> void:
	block_animation.hide()
