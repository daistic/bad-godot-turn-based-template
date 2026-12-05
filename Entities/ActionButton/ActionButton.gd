class_name ActionButton

extends TextureButton

@onready var small_action_button: GameButton = $ParentTexture/SmallActionButton
@onready var strong_action_button: GameButton = $ParentTexture/StrongActionButton
@onready var equipment_icon: TextureRect = $ParentTexture/MarginContainer/HBoxContainer/EquipmentIcon
@onready var power_label: Label = $ParentTexture/MarginContainer/HBoxContainer/PowerLabel
@onready var durability_label: Label = $ParentTexture/MarginContainer/HBoxContainer/DurabilityLabel

@export var equipment: EquipmentStats

var equipment_max_durability: int

func change_equipment (_equipment: EquipmentStats) -> void:
	equipment = _equipment.duplicate()
	equipment_max_durability = equipment.durability
	
	update_equipment_ui()

func update_equipment_ui() -> void:
	if equipment.icon:
		equipment_icon.texture = equipment.icon
	else:
		print("equipment icon is not set")
	
	var power_stat: float = 0.0
	if equipment is SwordStats:
		power_stat = equipment.attack
	if equipment is ShieldStats:
		power_stat = equipment.defence
	
	power_label.text = "power:\n" + str(power_stat)
	durability_label.text = "usage:\n" + str(equipment.durability)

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
	
	update_equipment_ui()

func _on_strong_action_button_pressed() -> void:
	if equipment.durability > 0:
		SignalHub.emit_player_move(true, equipment)
		
		equipment.durability -= equipment_max_durability
		equipment.durability = clampf(equipment.durability, 0.0, INF)
	
	update_equipment_ui()
