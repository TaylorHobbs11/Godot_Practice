extends Node2D

@onready var bar_sprite: Sprite2D = $BarSprite
@onready var fish_sprite: Sprite2D = $FishSprite
@onready var fish_update_timer: Timer = $FishUpdateTimer
@onready var texture_progress_bar: TextureProgressBar = $Control/TextureProgressBar



@onready var y_range: float = $Control/NinePatchRect.custom_minimum_size.y - 10
var velocity: float
var fish_velocity: float
var progress: float = 30
var sprite_size: Vector2

func _ready() -> void:
	hide()
	sprite_size = bar_sprite.get_rect().size
	texture_progress_bar.value = progress
	print(sprite_size)
	
func _process(delta: float) -> void:
	if visible:
		velocity += 20 * delta
		bar_sprite.position.y += velocity * delta
		var half_bar_height = sprite_size.y / 2 - 2
		bar_sprite.position.y = clampf(bar_sprite.position.y, -y_range / 2.0 + half_bar_height, y_range / 2.0 - half_bar_height)
		
		fish_sprite.position.y += fish_velocity * delta
		fish_sprite.position.y = clampf(fish_sprite.position.y, -y_range/ 2.0, y_range / 2.0)
	
		var top_point = bar_sprite.position.y - sprite_size.y / 2
		var bot_point = bar_sprite.position.y + sprite_size.y / 2
		if fish_sprite.position.y >= top_point and fish_sprite.position.y <= bot_point:
			progress += 10 * delta
		else:
			progress -= 10 * delta
		texture_progress_bar.value = progress
func move_bar():
	velocity = -25

func reveal() -> void:
	show()
	fish_sprite.position.y = randf_range(-y_range / 2.0,  y_range / 2.0)
	fish_velocity = randf_range(-20, 20)


func _on_timer_timeout() -> void:
	fish_velocity = randf_range(-20, 20)
	fish_update_timer.wait_time = randf_range(1.0, 3.0)


func _on_texture_progress_bar_value_changed(value: float) -> void:
	if value >= 100:
		Data.change_item(Enum.Item.FISH, 1)
	if value <= 0 or value >= 100:
		hide()
		get_parent().stop_fishing()
