class_name ActionButton

extends TextureButton

@onready var small_action_button: GameButton = $ParentTexture/SmallActionButton
@onready var strong_action_button: GameButton = $ParentTexture/StrongActionButton
@onready var equipment_icon: TextureRect = $ParentTexture/MarginContainer/HBoxContainer/EquipmentIcon
@onready var power_label: Label = $ParentTexture/MarginContainer/HBoxContainer/PowerLabel
@onready var durability_label: Label = $ParentTexture/MarginContainer/HBoxContainer/DurabilityLabel

@export var equipment: EquipmentStats
@export var usage_preview_color: Color = Color(0.8, 0.8, 0.8)

var equipment_max_durability: int
var usage_preview_default_color: Color

func _ready() -> void:
	usage_preview_default_color = durability_label.label_settings.font_color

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

func _usage_cost_preview(_cost: int) -> void:
	var usage_preview: int = clamp((equipment.durability - _cost), 0, INF)
	
	durability_label.label_settings.font_color = usage_preview_color
	durability_label.text = "usage:\n" + str(usage_preview)

func _reset_usage_preview() -> void:
	durability_label.label_settings.font_color = usage_preview_default_color
	update_equipment_ui()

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
		equipment.durability = clamp(equipment.durability, 0, INF)
	
	update_equipment_ui()

func _on_small_action_button_mouse_entered() -> void:
	_usage_cost_preview(1)

func _on_strong_action_button_mouse_entered() -> void:
	_usage_cost_preview(equipment_max_durability)

func _on_small_action_button_mouse_exited() -> void:
	_reset_usage_preview()

func _on_strong_action_button_mouse_exited() -> void:
	_reset_usage_preview()
