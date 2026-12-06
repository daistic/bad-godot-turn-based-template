extends Node

const BGM_MAP: Dictionary[String, AudioStream] = {
	"Main Menu": preload("uid://boalta1pty0su"),
	"Battle": preload("uid://8jd631e62kqt")
}

const SFX_MAP: Dictionary[String, AudioStream] = {
	"Attack": preload("uid://dcx8ru23m2pcx"),
	"Click": preload("uid://bkfrpemqbhfj2"),
	"Heal": preload("uid://ckip0iov0ko7i"),
	"Purchase": preload("uid://b2cqpiycj1xer"),
	"Shield": preload("uid://bi0b45xgrbt1o")
}

var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer

func _ready() -> void:
	bgm_player = AudioStreamPlayer.new()
	bgm_player.volume_db = 2.0
	add_child(bgm_player)
	
	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)

func play_bgm(bgm: String) -> void:
	if !BGM_MAP.has(bgm):
		return
	
	if bgm_player.stream == BGM_MAP[bgm]:
		return
	
	bgm_player.stop()
	bgm_player.stream  = BGM_MAP[bgm]
	bgm_player.play()

func disable_bgm() -> void:
	bgm_player.stop()

func play_sfx(sfx: String) -> void:
	if !SFX_MAP.has(sfx):
		return
	
	sfx_player.stop()
	sfx_player.stream  = SFX_MAP[sfx]
	sfx_player.play()
