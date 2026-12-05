extends Node

const MAIN_MENU = preload("uid://dn50uohj4nkhp")
const BATTLE = preload("uid://br4o32xa2jdkk")
const GAME_WON = preload("uid://14k5onbv6lvk")

func go_to_main_menu_scene() -> void:
	get_tree().change_scene_to_packed(MAIN_MENU)

func go_to_battle_scene() -> void:
	get_tree().change_scene_to_packed(BATTLE)

func go_to_game_won_scene() -> void:
	get_tree().change_scene_to_packed(GAME_WON)
