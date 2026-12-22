extends Machine

@onready var timer: Timer = $Timer
@onready var sprite_2d: Sprite2D = $Sprite2D

@export var max_range: float = 150.0


func _on_timer_timeout() -> void:
	if get_tree().get_nodes_in_group("Enemies"):
		var nearest_blob = get_nearest_blob()
		if nearest_blob.position.distance_to(position) < max_range:
			SignalHub.emit_shoot_projectile(position, (nearest_blob.position - position).normalized())

func get_nearest_blob() -> CharacterBody2D:
	var blobs = get_tree().get_nodes_in_group("Enemies")
	var nearest = blobs[0]
	for blob in blobs:
		if blob.position.distance_to(position) <= nearest.position.distance_to(position):
			nearest = blob
	return nearest
