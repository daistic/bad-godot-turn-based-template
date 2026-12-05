extends Node

signal player_ready(player: Player)
signal player_move(is_strong_action: bool, equipment: EquipmentStats)
signal player_turn_finished
signal player_death

signal enemy_ready(enemy: Enemy)
signal enemy_death

signal sword_bought(sword: SwordStats)
signal shield_bought(shield: ShieldStats)

signal new_battle

func emit_player_ready(_player: Player) -> void:
	player_ready.emit(_player)

func emit_player_move(_is_strong_action: bool, _equipment: EquipmentStats) -> void:
	player_move.emit(_is_strong_action, _equipment)

func emit_player_turn_finished() -> void:
	player_turn_finished.emit()

func emit_player_death() -> void:
	player_death.emit()

func emit_enemy_ready(_enemy: Enemy) -> void:
	enemy_ready.emit(_enemy)

func emit_enemy_death() -> void:
	enemy_death.emit()

func emit_sword_bought(_sword: SwordStats) -> void:
	sword_bought.emit(_sword)

func emit_shield_bought(_shield: ShieldStats) -> void:
	shield_bought.emit(_shield)

func emit_new_battle() -> void:
	new_battle.emit()
