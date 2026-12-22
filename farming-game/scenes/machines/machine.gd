class_name Machine extends StaticBody2D

const GROUP_NAME: String = "Machines"

var coord: Vector2i

func _enter_tree() -> void:
	add_to_group(GROUP_NAME)

func setup(pos: Vector2i, _level: Node2D, parent: Node2D) -> void:
	coord = pos / Data.TILE_SIZE
	position = pos
	parent.add_child(self)

func delete(delete_coord: Vector2i) -> void:
	if coord == delete_coord:
		queue_free()
