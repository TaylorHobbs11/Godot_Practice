extends Control

@onready var grid_container: GridContainer = $GridContainer

var shop_button_scene: PackedScene = preload("uid://cg28vjfqieo2u")

func _ready() -> void:
	SignalHub.press.connect(_on_press)

func reveal(shop_type: Enum.Shop = Enum.Shop.HAT) -> void:
	show()
	for child in grid_container.get_children():
		child.queue_free()
	var unlocked = Data.shop_connection[shop_type]["tracker"]
	var all = Data.shop_connection[shop_type]["all"]
	var available = (unlocked + all).filter(func(x): return not (x in all and x in unlocked))
	if available:
		for item_enum in available:
			var shop_button = shop_button_scene.instantiate()
			shop_button.setup(shop_type, item_enum, grid_container)
		await get_tree().process_frame
		grid_container.get_child(0).grab_focus()
	else:
		SignalHub.emit_close()
		get_tree().get_first_node_in_group("ResourceUI").hide()

func _on_press(shop_type: Enum.Shop) -> void:
	reveal(shop_type)
