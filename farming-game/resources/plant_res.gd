class_name PlantResource extends Resource

@export var texture: Texture2D
@export var icon_texture: Texture
@export var plant_name: String
@export var grow_speed: float = 1
@export var h_frames: int = 3
@export var death_max: int = 3

var age: float
var death_count: float = 0:
	set(value):
		death_count = value
		emit_changed()
var dead: bool:
	set(value):
		dead = value
		emit_changed()
#var reward: Enum.Item

#func setup(seed_enum: Enum.Seed, reward_item: Enum.Item) -> void:
#	texture = load(Data.PLANT_DATA[seed_enum]["texture"])
#	icon_texture = load(Data.PLANT_DATA[seed_enum]["icon_texture"])
#	plant_name = Data.PLANT_DATA[seed_enum]["name"]
#	grow_speed = Data.PLANT_DATA[seed_enum]["grow_speed"]
#	h_frames = Data.PLANT_DATA[seed_enum]["h_frames"]
#	death_max = Data.PLANT_DATA[seed_enum]["death_max"]
#	reward = reward_item

func setup(seed_enum: Enum.Seed) -> void:
	texture = load(Data.PLANT_DATA[seed_enum]["texture"])
	icon_texture = load(Data.PLANT_DATA[seed_enum]["icon_texture"])
	plant_name = Data.PLANT_DATA[seed_enum]["name"]
	grow_speed = Data.PLANT_DATA[seed_enum]["grow_speed"]
	h_frames = Data.PLANT_DATA[seed_enum]["h_frames"]
	death_max = Data.PLANT_DATA[seed_enum]["death_max"]

func grow(sprite: Sprite2D):
	age = min(age + grow_speed, h_frames)
	sprite.frame = int(age)

func get_complete() -> bool:
	return age >= h_frames

func die() -> bool:
	death_count += 1
	if death_count >= death_max:
		emit_changed()
		return true
	return false

func damage() -> void:
	death_count += 1
