extends Control

@onready var grid_container: GridContainer = $GridContainer

var shop_button_scene: PackedScene = preload("uid://cg28vjfqieo2u")

#func _ready() -> void:
#	reveal(Enum.Shop.MAIN)

func reveal(shop_type: Enum.Shop = Enum.Shop.HAT) -> void:
	show()
	for item_enum in Data.STYLE_UPGRADES if shop_type == Enum.Shop.HAT else Data.MACHINE_UPGRADE_COST:
		var shop_button = shop_button_scene.instantiate()
		shop_button.setup(shop_type, item_enum, grid_container)
	await get_tree().process_frame
	grid_container.get_child(0).grab_focus()
