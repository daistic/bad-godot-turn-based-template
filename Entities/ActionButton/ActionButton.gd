class_name ActionButton

extends TextureButton

@onready var small_action_button: GameButton = $ParentTexture/SmallActionButton
@onready var strong_action_button: GameButton = $ParentTexture/StrongActionButton

@export var equipment: EquipmentStats

var equipment_max_durability: int

func change_equipment (_equipment: EquipmentStats) -> void:
	equipment = _equipment.duplicate()
	
	equipment_max_durability = equipment.durability

func _on_mouse_entered() -> void:
	small_action_button.show()
	strong_action_button.show()

func _on_mouse_exited() -> void:
	small_action_button.hide()
	strong_action_button.hide()

func _on_small_action_button_pressed() -> void:
	if equipment.durability > 0:
		SignalHub.emit_player_move(false, equipment)
		
		equipment.durability -= 1

func _on_strong_action_button_pressed() -> void:
	if equipment.durability > 0:
		SignalHub.emit_player_move(true, equipment)
		
		equipment.durability -= equipment_max_durability
