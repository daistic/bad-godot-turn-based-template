class_name ShopMenu

extends TextureRect

@onready var bp_label: Label = $BPLabel

@export var upgrade_health_amount: float = 1.5
@export var upgrrade_attack_amount: float = 1.0
@export var upgrade_defence_amount: float = 1.0
@export var heal_amount: float = 2.5
@export var upgrade_cost: int = 150
@export var repair_cost: int = 150

var buying_player: Player
var sword_on_stock: SwordStats
var shield_on_stock: ShieldStats

func setup_shop(_player: Player) -> void:
	buying_player = _player
	sword_on_stock = GameManager.sword_list.pick_random()
	shield_on_stock = GameManager.shield_list.pick_random()
	
	_update_bp_label()

func _update_bp_label() -> void:
	bp_label.text = "BP: " + str(GameManager.battle_points)

func _on_upgrade_button_pressed() -> void:
	buying_player.stats.max_health += upgrade_health_amount
	buying_player.stats.attack += upgrrade_attack_amount
	buying_player.stats.defence += upgrade_defence_amount
	buying_player.update_health_bar()
	
	GameManager.battle_points -= repair_cost
	_update_bp_label()

func _on_repair_button_pressed() -> void:
	buying_player.current_health += heal_amount
	
	buying_player.current_health = clampf(
		buying_player.current_health,
		0.0,
		buying_player.stats.max_health
	)
	buying_player.update_health_bar()
	
	GameManager.battle_points -= repair_cost
	_update_bp_label()
