extends StaticBody2D

const GROUP_NAME: String = "Plants"

@export var resource: PlantResource
@onready var flash_sprite_2d: Sprite2D = $FlashSprite2D


var coord: Vector2i


func _enter_tree() -> void:
	add_to_group(GROUP_NAME)

func setup(grid_coord: Vector2i, parent: Node2D, plant_resource: PlantResource):
	position = grid_coord * Data.TILE_SIZE + Vector2i(8,5)
	parent.add_child(self)
	coord = grid_coord
	resource = plant_resource
	flash_sprite_2d.texture = resource.texture
	resource.connect("changed", update)

func update() -> void:
	if resource.death_count >= resource.death_max:
		queue_free()

func damage() -> void:
	resource.damage()

func grow(watered: bool) -> void:
	if watered:
		resource.grow(flash_sprite_2d)
	else:
		if resource.die():
			queue_free()


func _on_collision_area_body_entered(_body: Node2D) -> void:
	if resource.get_complete():
		flash_sprite_2d.flash(0.2, 0.4, queue_free)
		SignalHub.death.emit(coord)
		resource.dead = true
		# My Solution to what the Udemy Course wanted me to do. Since the name in the Enum.Item is the same as the plant resource name just uppercased all I did was take the name and uppercased all of it and still get the same result with less code.
		var upper_case_plant_name: String = resource.plant_name.to_upper()
		Data.change_item(Enum.Item[upper_case_plant_name], randi_range(2,4))
