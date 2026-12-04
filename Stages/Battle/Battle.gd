class_name Battle

extends Node2D

@onready var sword_button: TextureButton = $CanvasLayer/BattleUI/SwordButton
@onready var shield_button: TextureButton = $CanvasLayer/BattleUI/ShieldButton

var current_player: Player
var current_enemy: Enemy

func _enter_tree() -> void:
	SignalHub.player_ready.connect(_on_player_ready)
	SignalHub.enemy_ready.connect(_on_enemy_ready)

func _ready() -> void:
	sword_button.pressed.connect(_on_sword_button_clicked)
	shield_button.pressed.connect(_on_shield_button_clicked)

func _on_player_ready(_player: Player) -> void:
	current_player = _player
	_initialize_battle()

func _on_enemy_ready(_enemy: Enemy) -> void:
	current_enemy = _enemy
	_initialize_battle()

func _initialize_battle() -> void:
	if (current_player != null) and (current_enemy != null):
		start_battle()

func start_battle() -> void:
	print(current_player.name, current_enemy.name)

func _on_sword_button_clicked() -> void:
	print("player attacked")

func _on_shield_button_clicked() -> void:
	print("player defended")
