class_name Battle

extends Node2D

@onready var battle_ui: Control = $CanvasLayer/BattleUI
@onready var shop_ui: Control = $CanvasLayer/ShopUI

@onready var battle_points_label: Label = $CanvasLayer/BattleUI/BattlePointsLabel
@onready var progress_label: Label = $CanvasLayer/BattleUI/ProgressLabel
@onready var sword_button: ActionButton = $CanvasLayer/BattleUI/SwordButton
@onready var shield_button: ActionButton = $CanvasLayer/BattleUI/ShieldButton
@onready var emergency_shop_button: ShopButton = $CanvasLayer/BattleUI/EmergencyShopButton
@onready var shop_menu: ShopMenu = $CanvasLayer/ShopUI/ShopMenu
@onready var camera_2d: GameCamera = $Camera2D

@onready var enemy_spawn_point: Node2D = $EnemySpawnPoint

@export var starting_player_stats: CharacterStats 
@export var starting_sword: SwordStats
@export var starting_shield: ShieldStats

@export var heal_icon: CompressedTexture2D
@export var heal_amount: float = 2.0
@export var emergency_repair_cost: int = 150
@export var emergency_equipment_cost_modifier: int = 125

var current_player: Player
var current_enemy: Enemy

var player_defence_modifier: float = 0.0
var enemy_defence_modifier: float = 0.0

var current_progress: int = 0

var emergency_equipment: EquipmentStats
var is_emergency_repair_type: bool

func _enter_tree() -> void:
	SignalHub.new_battle.connect(_on_new_battle)
	
	SignalHub.player_ready.connect(_on_player_ready)
	SignalHub.player_move.connect(_on_player_move)
	
	SignalHub.enemy_ready.connect(_on_enemy_ready)
	
	SignalHub.sword_bought.connect(_on_sword_bought)
	SignalHub.shield_bought.connect(_on_shield_bought)

func _ready() -> void:
	SoundManager.play_bgm("Battle")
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
	
	update_battle_points_label(0)
	progress_label.text = str(current_progress + 1) + "/" + str(GameManager.enemy_list.size())
	generate_random_emergency()
	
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
		
		current_enemy.play_block_animation()
		SoundManager.play_sfx("Shield")
	
	if equipment != null:
		if equipment is SwordStats:
			var true_damage = equipment.attack
			
			if is_strong_action:
				true_damage *= equipment.strong_action_modifier
			
			var total_defence = current_enemy.stats.defence + enemy_defence_modifier
			var damage_taken = clampf(true_damage - total_defence, 0.0, INF)
			current_enemy.current_health -= damage_taken
			
			current_enemy.play_slash_animation()
			current_enemy.update_health_bar()
			SoundManager.play_sfx("Attack")
		
		if equipment is ShieldStats:
			player_defence_modifier = equipment.defence
			
			if is_strong_action:
				player_defence_modifier *= equipment.strong_action_modifier
			
			current_player.play_block_animation()
			SoundManager.play_sfx("Shield")
	
	
	if current_enemy.next_move == Enemy.Moves.ATTACK:
		var rng = RandomNumberGenerator.new()
		var enemy_attack = rng.randf_range(
			current_enemy.stats.attack - 1.3, current_enemy.stats.attack
		)
		
		var total_defence = current_player.stats.defence + player_defence_modifier
		var enemy_damage = clampf(enemy_attack - total_defence, 0.0, INF)
		current_player.current_health -= enemy_damage
		
		current_player.play_slash_animation()
		current_player.update_health_bar()
		camera_2d.trigger_shake()
		
		GameManager.battle_points += floori(enemy_attack * 100)
		update_battle_points_label(0)
		
		SoundManager.play_sfx("Attack")
	
	check_battle_state()
	generate_random_emergency()
	
	SignalHub.emit_player_turn_finished()

func generate_random_emergency() -> void:
	var rng = RandomNumberGenerator.new().randf_range(0.0, 1.0)
	
	if rng <= 0.5:
		emergency_equipment = GameManager.sword_list.pick_random()
		is_emergency_repair_type = false
	elif rng <= 0.9:
		emergency_equipment = GameManager.shield_list.pick_random()
		is_emergency_repair_type = false
	else:
		emergency_equipment = null
		is_emergency_repair_type = true
	
	draw_emergency_button()

func draw_emergency_button() -> void:
	if is_emergency_repair_type:
		emergency_shop_button.texture_rect.texture = heal_icon
		emergency_shop_button.label.text = str(emergency_repair_cost) + " BP"
	else:
		emergency_shop_button.texture_rect.texture = emergency_equipment.icon
		emergency_shop_button.label.text = str(emergency_equipment.bp_cost + emergency_equipment_cost_modifier) + " BP"

func check_battle_state() -> void:
	if current_enemy.current_health <= 0:
		current_progress += 1
		
		if (current_progress + 1) > GameManager.enemy_list.size():
			SceneManager.go_to_game_won_scene()
		
		current_enemy.queue_free()
		battle_ui.hide()
		shop_ui.show()
		shop_menu.setup_shop(current_player)
		
		return
	else:
		current_enemy.prepare_next_move()
	
	if current_player.current_health <= 0:
		SceneManager.go_to_main_menu_scene()

func _on_sword_bought(_sword: SwordStats) -> void:
	sword_button.change_equipment(_sword)
	print(_sword.attack)

func _on_shield_bought(_shield: ShieldStats) -> void:
	shield_button.change_equipment(_shield)
	print(_shield.defence)

func update_battle_points_label(_cost: int) -> void:
	GameManager.battle_points -= _cost
	battle_points_label.text = "BP " + str(GameManager.battle_points)

func _on_emergency_shop_button_pressed() -> void:
	if is_emergency_repair_type:
		if (GameManager.battle_points - emergency_repair_cost) <= 0:
			return
		
		current_player.current_health += heal_amount
		
		current_player.current_health = clampf(
			current_player.current_health,
			0.0,
			current_player.stats.max_health
		)
		current_player.update_health_bar()
		
		update_battle_points_label(emergency_repair_cost)
	else:
		if (GameManager.battle_points - (emergency_equipment.bp_cost + emergency_equipment_cost_modifier)) <= 0:
			return
		
		if emergency_equipment is SwordStats:
			SignalHub.emit_sword_bought(emergency_equipment)
			update_battle_points_label(emergency_equipment.bp_cost + emergency_equipment_cost_modifier)
		
		if emergency_equipment is ShieldStats:
			SignalHub.emit_shield_bought(emergency_equipment)
			update_battle_points_label(emergency_equipment.bp_cost + emergency_equipment_cost_modifier)
	
	SignalHub.emit_player_move(false, null)
	SoundManager.play_sfx("Purchase")

func _on_reset_button_pressed() -> void:
	SoundManager.play_sfx("Click")
	SceneManager.go_to_main_menu_scene()
