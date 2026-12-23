extends StaticBody2D

const GROUP_NAME: String = "Objects"

var apple_scene: PackedScene = preload("uid://ywyborxr64at")

@onready var flash_sprite_2d: Sprite2D = $FlashSprite2D
@onready var apple_spawn_positions: Node2D = $AppleSpawnPositions
@onready var apples: Node2D = $Apples
@onready var stump: Sprite2D = $Stump
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

var health: int = 3:
	set(value):
		health = value
		if health <= 0:
			flash_sprite_2d.hide()
			stump.show()
			var shape = RectangleShape2D.new()
			shape.size = Vector2(12,6)
			collision_shape_2d.shape = shape
			collision_shape_2d.position.y = 8
			Data.change_item(Enum.Item.WOOD, randi_range(2,4))


func _ready() -> void:
	flash_sprite_2d.frame = [0,1].pick_random()
	create_apples(randi_range(0,3))

func _enter_tree() -> void:
	add_to_group(GROUP_NAME)

func hit(tool: Enum.Tool):
	if tool == Enum.Tool.AXE:
		flash_sprite_2d.flash()
		health -= 1
		get_apple()

func create_apples(num: int) -> void:
	var apple_markers = apple_spawn_positions.get_children().duplicate(true)
	for i in num:
		var position_marker = apple_markers.pop_at(randi_range(0, apple_markers.size() - 1))
		var apple = apple_scene.instantiate()
		apple.position = position_marker.position
		apples.add_child(apple)

func get_apple():
	if apples.get_children():
		apples.get_children().pick_random().queue_free()
		Data.change_item(Enum.Item.APPLE, 1)

func reset():
	if health > 0:
		for apple in apples.get_children():
			apple.queue_free()
		create_apples(randi_range(0,3))
		health = 3
