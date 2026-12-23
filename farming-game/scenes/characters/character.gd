extends CharacterBody2D

const GROUP_NAME : String = "Character"

@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var dialog: Control = $Dialog

@export var dialog_array: Array[String]
@export var final_dialog: String
@export var character_texture: Texture2D
@export var shop_type: Enum.Shop
@export var has_fin_animation: bool

var player: CharacterBody2D
var direction: Vector2i
var dialog_index: int

func _enter_tree() -> void:
	add_to_group(GROUP_NAME)

func _ready() -> void:
	sprite_2d.texture = character_texture

func _process(_delta: float) -> void:
	if player:
		if player.position.distance_to(position) > 30:
			dialog.hide()
			dialog_index = 0


func interact(player_character: CharacterBody2D) -> void:
	player = player_character
	var raw_direction = (player_character.position - position).normalized()
	direction = Vector2i(round(raw_direction.x), round(raw_direction.y))
	sprite_2d.frame_coords.y = {
		Vector2i.DOWN: 0,
		Vector2i.LEFT: 1,
		Vector2i.RIGHT: 2,
		Vector2i.UP: 3,
	}[direction]
	
	dialog.show()
	if dialog_index < dialog_array.size():
		dialog.set_text(dialog_array[dialog_index])
		dialog_index += 1
	else:
		if Data.shop_connection[shop_type]["tracker"].size() == Data.shop_connection[shop_type]["all"].size():
			dialog.set_text(final_dialog)
			if has_fin_animation:
				var tween = create_tween()
				tween.tween_property(sprite_2d, "frame", 23, 1.6).from(16)
				tween.tween_property(sprite_2d, "frame", 0, 0)
		else:
			dialog.hide()
			dialog_index = 0
			SignalHub.emit_open_shop(shop_type)
			get_tree().get_first_node_in_group("ResourceUI").reveal(false)
		
