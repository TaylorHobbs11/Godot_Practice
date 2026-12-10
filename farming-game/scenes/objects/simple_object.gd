@tool
extends StaticBody2D

#@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export_range(0,3,1) var size: int:
	set(value):
		size = value
		$Sprite2D.frame_coords = Vector2(size, style)
@export_enum("Bush", "Rock") var style: int:
	set(value):
		style = value
		$Sprite2D.frame_coords = Vector2(size, style)

@export var random_bool: bool
@export_tool_button("Randomize", "Callable") var randomizer = randomize


func _ready() -> void:
	if random_bool:
		size = randi_range(0, $Sprite2D.hframes - 1)
		style = [0,1].pick_random()
	$Sprite2D.frame_coords = Vector2(size, style)
	collision_shape_2d.disabled = size < 2
	z_index = -1 if size < 2 else 0

func randomize():
	size = randi_range(0, $Sprite2D.hframes - 1)
	style = [0,1].pick_random()
	$Sprite2D.frame_coords = Vector2(size, style)
