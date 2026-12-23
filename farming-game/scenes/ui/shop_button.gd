extends Button

const ICON_PATHS = {
	Enum.Item.WOOD: "res://graphics/icons/wood.png",
	Enum.Item.FISH: "res://graphics/icons/goldfish.png",
	Enum.Item.APPLE: "res://graphics/icons/apple.png",
	Enum.Item.CORN: "res://graphics/icons/corn.png",
	Enum.Item.WHEAT: "res://graphics/icons/wheat.png",
	Enum.Item.PUMPKIN: "res://graphics/icons/pumpkin.png",
	Enum.Item.TOMATO: "res://graphics/icons/tomato.png"
}

@onready var color_rect: ColorRect = $VBoxContainer/ColorRect
@onready var icon_texture_rect: TextureRect = $VBoxContainer/ColorRect/IconTextureRect
@onready var name_label: Label = $VBoxContainer/VBoxContainer/NameLabel
@onready var cost_texture_rect_1: TextureRect = $VBoxContainer/VBoxContainer/Control/CostHBoxContainer/HBoxContainer/CostTextureRect1
@onready var cost_label_1: Label = $VBoxContainer/VBoxContainer/Control/CostHBoxContainer/HBoxContainer/CostLabel1
@onready var cost_texture_rect_2: TextureRect = $VBoxContainer/VBoxContainer/Control/CostHBoxContainer/HBoxContainer2/CostTextureRect2
@onready var cost_label_2: Label = $VBoxContainer/VBoxContainer/Control/CostHBoxContainer/HBoxContainer2/CostLabel2
@onready var back_ground: Panel = $BackGround

var item_enum
var shop_type: Enum.Shop
var source
var unlock: Array


func setup(new_shop_type, new_item_enum, parent: GridContainer) -> void:
	item_enum = new_item_enum
	shop_type = new_shop_type
	parent.add_child(self)
	source = Data.STYLE_UPGRADES if shop_type == Enum.Shop.HAT else Data.MACHINE_UPGRADE_COST
	var data = source[item_enum]
	unlock = Data.unlocked_machines if shop_type == Enum.Shop.MAIN else Data.unlocked_styles
	color_rect.color = data["color"]
	icon_texture_rect.texture = data["icon"]
	name_label.text = data["name"]
	cost_label_1.text = str(data["cost"].values()[0])
	cost_label_2.text = str(data["cost"].values()[1])
	var icon_1 = load(ICON_PATHS[data["cost"].keys()[0]])
	var icon_2 = load(ICON_PATHS[data["cost"].keys()[1]])
	cost_texture_rect_1.texture = icon_1
	cost_texture_rect_2.texture = icon_2


func _on_focus_entered() -> void:
	back_ground.theme_type_variation = "FocusPanel"

func _on_focus_exited() -> void:
	back_ground.theme_type_variation = ""


func _on_pressed() -> void:
	var cost_enums = source[item_enum]["cost"].keys()
	var cost_values = source[item_enum]["cost"].values()
	
	if Data.items[cost_enums[0]] >= cost_values[0] and Data.items[cost_enums[1]] >= cost_values[1]:
		unlock.append(item_enum)
		Data.change_item(cost_enums[0], -cost_values[0], false)
		Data.change_item(cost_enums[1], -cost_values[1], false)
		SignalHub.emit_press(shop_type)
