extends Control

func _ready() -> void:
	SoundManager.play_bgm("Main Menu")

func _on_play_button_pressed() -> void:
	SoundManager.play_sfx("Click")
	SceneManager.go_to_battle_scene()
