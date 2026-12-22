extends CharacterBody2D


const GROUP_NAME1: String = "Objects"
const GROUP_NAME2: String = "Enemies"

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var flash_sprite_2d: Sprite2D = $FlashSprite2D
@onready var player: CharacterBody2D = get_tree().get_first_node_in_group("Player")

var direction: Vector2
var move_speed: float = 20
var push_distance: float = 130
var push_direction: Vector2
var health: int = 3:
	set(value):
		health = value
		if health <= 0:
			death()
var plant_target: StaticBody2D
var active: bool = true

func setup(start_position: Vector2, target, parent) -> void:
	position = start_position
	parent.add_child(self)
	plant_target = target

func _enter_tree() -> void:
	add_to_group(GROUP_NAME1)
	add_to_group(GROUP_NAME2)

func _physics_process(_delta: float) -> void:
	if plant_target:
		direction = (plant_target.position - position).normalized()
		velocity = move_speed * direction + push_direction
		move_and_slide()
		if position.distance_to(plant_target.position) < 10 and active:
			plant_target.damage()
			active = false
			death()
	else:
		death()

func push(dir = Vector2.ZERO) -> void:
	var tween = get_tree().create_tween()
	var target_direction = dir if dir else (player.position - position).normalized()
	var target = target_direction * -1 * push_distance
	tween.tween_property(self, "push_direction", target, 0.1)
	tween.tween_property(self, "push_direction", Vector2.ZERO, 0.2)

func death() -> void:
	move_speed = 0
	animation_player.current_animation = "death_down"
	

func hit(tool: Enum.Tool, dir = Vector2.ZERO):
	if tool == Enum.Tool.SWORD:
		flash_sprite_2d.flash()
		push(dir)
		health -= 1
