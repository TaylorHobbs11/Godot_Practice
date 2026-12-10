extends Control

const TOOL_TEXTURES = {
	Enum.Tool.AXE: preload("res://graphics/icons/axe.png"),
	Enum.Tool.HOE: preload("res://graphics/icons/hoe.png"),
	Enum.Tool.WATER: preload("res://graphics/icons/water.png"),
	Enum.Tool.SWORD: preload("res://graphics/icons/sword.png"),
	Enum.Tool.FISH: preload("res://graphics/icons/fish.png"),
	Enum.Tool.SEED: preload("res://graphics/icons/wheat.png"),
	}

const SEED_TEXTURES = {
	Enum.Seed.CORN: preload("res://graphics/icons/corn.png"),
	Enum.Seed.PUMPKIN: preload("res://graphics/icons/pumpkin.png"),
	Enum.Seed.TOMATO: preload("res://graphics/icons/tomato.png"),
	Enum.Seed.WHEAT: preload("res://graphics/icons/wheat.png"),
	}

var tool_texture_scene: PackedScene = preload("uid://b2xy54y1oga62")

@onready var seed_container: HBoxContainer = $SeedContainer
@onready var tool_container: HBoxContainer = $ToolContainer
@onready var hide_timer: Timer = $HideTimer

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	tool_container.hide()
	seed_container.hide()
	texture_setup(Enum.Tool.values(), TOOL_TEXTURES, tool_container)
	texture_setup(Enum.Seed.values(), SEED_TEXTURES, seed_container)
	
func reveal(tool: bool) -> void:
	hide_timer.start()

	var current_container = tool_container if tool else seed_container
	tool_container.hide()
	seed_container.hide()
	current_container.show()
	var target: Enum.Tool = get_parent().current_tool if tool else get_parent().current_seed
	
	for texture in current_container.get_children():
		texture.highlight(target == texture.tool_enum)

func texture_setup(enum_list: Array, textures: Dictionary, container: HBoxContainer):
	for enum_id in enum_list:
		var tool_texture = tool_texture_scene.instantiate()
		tool_texture.setup(enum_id, textures[enum_id])
		container.add_child(tool_texture)


func _on_hide_timer_timeout() -> void:
	tool_container.hide()
	seed_container.hide()
