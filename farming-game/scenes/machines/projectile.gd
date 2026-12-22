extends Area2D

@export var speed: float = 96.0

var direction: Vector2

func setup(start_position: Vector2, new_direction: Vector2) -> void:
	position = start_position
	direction = new_direction

func _process(delta: float) -> void:
	position += direction * speed * delta


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Enemies"):
		body.hit(Enum.Tool.SWORD, direction * -1)
	queue_free()


func _on_timer_timeout() -> void:
	queue_free()
