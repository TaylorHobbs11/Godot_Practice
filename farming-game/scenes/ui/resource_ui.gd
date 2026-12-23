extends Control

@onready var hide_timer: Timer = $HideTimer

const GROUP_NAME: String = "ResourceUI"
const TEXTURES = {
	Enum.Item.WOOD: preload("res://graphics/icons/wood.png"),
	Enum.Item.APPLE: preload("res://graphics/icons/apple.png"),
	Enum.Item.FISH: preload("res://graphics/icons/goldfish.png"),
	Enum.Item.CORN: preload("res://graphics/icons/corn.png"),
	Enum.Item.TOMATO: preload("res://graphics/icons/tomato.png"),
	Enum.Item.PUMPKIN: preload("res://graphics/icons/pumpkin.png"),
	Enum.Item.WHEAT: preload("res://graphics/icons/wheat.png")}

@onready var h_box_container: HBoxContainer = $HBoxContainer

var resource_texture_scene: PackedScene = preload("uid://b4m5i8hgi2jbx")

func _enter_tree() -> void:
	add_to_group(GROUP_NAME)
	
func _ready() -> void:
	hide()
	for i: Enum.Item in Data.items.keys():
		var resource_texture = resource_texture_scene.instantiate()
		resource_texture.setup(i, TEXTURES[i])
		h_box_container.add_child(resource_texture)

func reveal(auto_hide: bool = true) -> void:
	for i in h_box_container.get_children():
		i.update()
	show()
	if auto_hide:
		hide_timer.start()


func _on_hide_timer_timeout() -> void:
	hide()
