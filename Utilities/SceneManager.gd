extends Node

const MAIN_MENU = preload("uid://dn50uohj4nkhp")
const BATTLE = preload("uid://br4o32xa2jdkk")

func go_to_main_menu_scene() -> void:
	get_tree().change_scene_to_packed(MAIN_MENU)

func go_to_battle_scene() -> void:
	get_tree().change_scene_to_packed(BATTLE)
