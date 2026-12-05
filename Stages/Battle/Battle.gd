class_name Battle

extends Node2D

@onready var sword_button: ActionButton = $CanvasLayer/BattleUI/SwordButton
#@onready var shield_button: ActionButton = $CanvasLayer/BattleUI/ShieldButton

@export var starting_player_stats: CharacterStats 
@export var starting_sword: SwordStats
@export var starting_shield: ShieldStats

var current_player: Player
var current_enemy: Enemy

var player_defence_modifier: float = 0.0
var enemy_defence_modifier: float = 0.0

func _enter_tree() -> void:
	SignalHub.player_ready.connect(_on_player_ready)
	SignalHub.player_move.connect(_on_player_move)
	
	SignalHub.enemy_ready.connect(_on_enemy_ready)

#func _ready() -> void:
	#sword_button.pressed.connect(_on_sword_button_clicked)
	#shield_button.pressed.connect(_on_shield_button_clicked)

func _on_player_ready(_player: Player) -> void:
	current_player = _player
	_initialize_battle()

func _on_enemy_ready(_enemy: Enemy) -> void:
	current_enemy = _enemy
	_initialize_battle()

func _initialize_battle() -> void:
	if (current_player != null) and (current_enemy != null):
		if not is_node_ready():
			await ready
		
		start_battle()

func start_battle() -> void:
	print(current_player.name, current_enemy.name)
	
	current_player.stats = starting_player_stats.duplicate()
	sword_button.change_equipment(starting_sword)
	
	current_enemy.stats = current_enemy.stats.duplicate()

func _on_player_move(
	is_strong_action: bool, equipment: EquipmentStats
	) -> void:
	
	if equipment is SwordStats:
		var true_damage = equipment.attack
		
		if is_strong_action:
			true_damage *= equipment.strong_action_modifier
		
		current_enemy.stats.health -= (
			true_damage - (current_enemy.stats.defence + enemy_defence_modifier)
			)
		
		print (true_damage, " ", current_enemy.stats.health)
	
	if equipment is ShieldStats:
		player_defence_modifier = equipment.defence
		
		if is_strong_action:
			player_defence_modifier *= equipment.strong_action_modifier
		
		print (player_defence_modifier)
