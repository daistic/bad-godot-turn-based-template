class_name Battle

extends Node2D

@onready var battle_ui: Control = $CanvasLayer/BattleUI
@onready var shop_ui: Control = $CanvasLayer/ShopUI

@onready var battle_points_label: Label = $CanvasLayer/BattleUI/BattlePointsLabel
@onready var sword_button: ActionButton = $CanvasLayer/BattleUI/SwordButton
@onready var shield_button: ActionButton = $CanvasLayer/BattleUI/ShieldButton
@onready var shop_menu: ShopMenu = $CanvasLayer/ShopUI/ShopMenu

@onready var enemy_spawn_point: Node2D = $EnemySpawnPoint

@export var starting_player_stats: CharacterStats 
@export var starting_sword: SwordStats
@export var starting_shield: ShieldStats

var current_player: Player
var current_enemy: Enemy

var player_defence_modifier: float = 0.0
var enemy_defence_modifier: float = 0.0

var current_progress: int = 0

func _enter_tree() -> void:
	SignalHub.new_battle.connect(_on_new_battle)
	
	SignalHub.player_ready.connect(_on_player_ready)
	SignalHub.player_move.connect(_on_player_move)
	
	SignalHub.enemy_ready.connect(_on_enemy_ready)
	
	SignalHub.sword_bought.connect(_on_sword_bought)
	SignalHub.shield_bought.connect(_on_shield_bought)

func _ready() -> void:
	_on_new_battle()

func _on_new_battle() -> void:
	var new_enemy = GameManager.enemy_list[current_progress].instantiate()
	enemy_spawn_point.add_child(new_enemy)
	
	battle_ui.show()
	shop_ui.hide()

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
	
	update_battle_points_label()
	
	if current_progress == 0:
		current_player.stats = starting_player_stats.duplicate()
		sword_button.change_equipment(starting_sword)
		shield_button.change_equipment(starting_shield)
	
	current_enemy.stats = current_enemy.stats.duplicate()
	current_enemy.prepare_next_move()

func _on_player_move(
	is_strong_action: bool, equipment: EquipmentStats
	) -> void:
	
	if current_enemy.next_move == Enemy.Moves.DEFEND:
		enemy_defence_modifier = current_enemy.shield
	
	if equipment is SwordStats:
		var true_damage = equipment.attack
		
		if is_strong_action:
			true_damage *= equipment.strong_action_modifier
		
		var total_defence = current_enemy.stats.defence + enemy_defence_modifier
		var damage_taken = clampf(true_damage - total_defence, 0.0, INF)
		current_enemy.current_health -= damage_taken
		
		current_enemy.update_health_bar()
		print(true_damage, " ", current_enemy.current_health)
	
	if equipment is ShieldStats:
		player_defence_modifier = equipment.defence
		
		if is_strong_action:
			player_defence_modifier *= equipment.strong_action_modifier
		
	
	if current_enemy.next_move == Enemy.Moves.ATTACK:
		var rng = RandomNumberGenerator.new()
		var enemy_attack = rng.randf_range(
			current_enemy.stats.attack - 1.5, current_enemy.stats.attack
		)
		
		var total_defence = current_player.stats.defence + player_defence_modifier
		var enemy_damage = clampf(enemy_attack - total_defence, 0.0, INF)
		current_player.current_health -= enemy_damage
		
		current_player.update_health_bar()
		
		GameManager.battle_points += floori(enemy_attack * 100)
		update_battle_points_label()
		
		print(enemy_damage, " ", current_player.current_health)
	
	check_battle_state()
	
	SignalHub.emit_player_turn_finished()

func check_battle_state() -> void:
	if current_enemy.current_health <= 0:
		current_progress += 1
		
		current_enemy.queue_free()
		battle_ui.hide()
		shop_ui.show()
		shop_menu.setup_shop(current_player)
		
		return
	else:
		current_enemy.prepare_next_move()
	
	if current_player.current_health <= 0:
		pass

func _on_sword_bought(_sword: SwordStats) -> void:
	sword_button.change_equipment(_sword)
	print(_sword.attack)

func _on_shield_bought(_shield: ShieldStats) -> void:
	shield_button.change_equipment(_shield)
	print(_shield.defence)

func update_battle_points_label() -> void:
	battle_points_label.text = "BP " + str(GameManager.battle_points)
