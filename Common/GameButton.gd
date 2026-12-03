class_name GameButton

extends TextureButton

@export var hover_color: Color = Color(0.8, 0.8, 0.8)
@export var disabled_color: Color = Color(0.8, 0.8, 0.8)

var original_color: Color
var tween: Tween

func _enter_tree() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	pressed.connect(_on_pressed)

func _ready() -> void:
	original_color = modulate
	
	if disabled:
		_modulate_color(disabled_color)

func _on_mouse_entered() -> void:
	if disabled == false:
		_modulate_color(hover_color)

func _on_mouse_exited() -> void:
	if disabled == false:
		_modulate_color(original_color)

func _on_pressed() -> void:
	if tween:
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0), 0.05)
	tween.tween_property(self, "modulate", Color(0.8, 0.8, 0.8), 0.05)
	
	SoundManager.play_sfx("Button Click")

func undisable_button() -> void:
	disabled = false
	_modulate_color(original_color)

func disable_button() -> void:
	disabled = true
	_modulate_color(disabled_color)

func _modulate_color(new_color: Color) -> void:
	if tween:
		tween.kill()
	
	tween = create_tween()
	tween.tween_property(self, "modulate", new_color, 0.05)
