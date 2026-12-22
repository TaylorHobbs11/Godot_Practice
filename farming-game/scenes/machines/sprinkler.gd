extends Machine

@onready var gpu_particles_2d: GPUParticles2D = $GPUParticles2D
@onready var animated_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D


func setup(pos: Vector2i, level: Node2D, parent: Node2D) -> void:
	super.setup(pos, level, parent)
	
	
func _on_timer_timeout() -> void:
	animated_sprite_2d.play("action")
	gpu_particles_2d.emitting = true
	await animated_sprite_2d.animation_finished
	animated_sprite_2d.play("default")
	SignalHub.emit_water_plants(coord)
