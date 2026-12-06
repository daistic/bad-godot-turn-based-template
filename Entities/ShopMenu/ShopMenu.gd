class_name ShopMenu

extends TextureRect

@onready var bp_label: Label = $BPLabel
@onready var synthesize_sword_button: ShopButton = $SynthesizeSwordButton
@onready var synthesize_shield_button: ShopButton = $SynthesizeShieldButton
@onready var upgrade_button: ShopButton = $UpgradeButton
@onready var repair_button: ShopButton = $RepairButton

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
	
	_update_synthesize_category()
	_update_upgrade_category()
	_update_repair_category()
	_update_bp_label()

func _update_synthesize_category() -> void:
	var sword_icon = sword_on_stock.icon
	if sword_icon:
		synthesize_sword_button.texture_rect.texture = sword_icon
	
	synthesize_sword_button.label.text = str(sword_on_stock.bp_cost) + " BP"
	
	var shield_icon = shield_on_stock.icon
	if shield_icon:
		synthesize_shield_button.texture_rect.texture = shield_icon
	
	synthesize_shield_button.label.text = str(shield_on_stock.bp_cost) + " BP"

func _update_upgrade_category() -> void:
	upgrade_button.label.text = str(upgrade_cost) + " BP"

func _update_repair_category() -> void:
	repair_button.label.text = str(repair_cost) + " BP"

func _update_bp_label(bp_cost: int = 0) -> void:
	GameManager.battle_points -= bp_cost
	bp_label.text = "BP: " + str(GameManager.battle_points)

func _on_upgrade_button_pressed() -> void:
	if (GameManager.battle_points - upgrade_cost) <= 0:
		return
	
	buying_player.stats.max_health += upgrade_health_amount
	buying_player.stats.attack += upgrrade_attack_amount
	buying_player.stats.defence += upgrade_defence_amount
	buying_player.update_health_bar()
	
	_update_bp_label(upgrade_cost)
	SoundManager.play_sfx("Purchase")

func _on_repair_button_pressed() -> void:
	if (GameManager.battle_points - repair_cost) <= 0:
		return
	
	buying_player.current_health += heal_amount
	
	buying_player.current_health = clampf(
		buying_player.current_health,
		0.0,
		buying_player.stats.max_health
	)
	buying_player.update_health_bar()
	
	_update_bp_label(repair_cost)
	SoundManager.play_sfx("Purchase")

func _on_synthesize_sword_button_pressed() -> void:
	if (GameManager.battle_points - sword_on_stock.bp_cost) <= 0:
		return
	
	SignalHub.emit_sword_bought(sword_on_stock)
	
	_update_bp_label(sword_on_stock.bp_cost)
	SoundManager.play_sfx("Purchase")

func _on_synthesize_shield_button_pressed() -> void:
	if (GameManager.battle_points - shield_on_stock.bp_cost) <= 0:
		return
	
	SignalHub.emit_shield_bought(shield_on_stock)
	
	_update_bp_label(shield_on_stock.bp_cost)
	SoundManager.play_sfx("Purchase")

func _on_next_battle_pressed() -> void:
	SignalHub.emit_new_battle()
	SoundManager.play_sfx("Click")
