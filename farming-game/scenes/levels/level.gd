extends Node2D


var plant_scene: PackedScene = preload("uid://boqy2w11hcfuy")
var plant_info_scene: PackedScene = preload("uid://2df4pd5knx20")
var projectile_scene: PackedScene = preload("uid://gbpjkq6ikogm")
var machine_scenes: Dictionary = {
	Enum.Machine.SPRINKLER: preload("uid://jagwlsp7f7ck"),
	Enum.Machine.SCARECROW: preload("uid://bofqkfrx24syk"),
	Enum.Machine.FISHER: preload("uid://drbptkvju1amb"),
}
var blob_scene: PackedScene = preload("uid://c1ngrhhxby0j6")

const MACHINE_PREVIEW_TEXTURES = {
	Enum.Machine.SPRINKLER: {'texture':preload("res://graphics/icons/sprinkler.png"), 'offset': Vector2i(0,0)},
	Enum.Machine.FISHER: {'texture':preload("res://graphics/icons/fisher.png"), 'offset': Vector2i(0,-4)},
	Enum.Machine.SCARECROW: {'texture':preload("res://graphics/icons/scarecrow.png"), 'offset': Vector2i(0,-4)},
	Enum.Machine.DELETE: {'texture':preload("res://graphics/icons/delete.png"), 'offset': Vector2i(0,0)}}

@onready var water_layer: TileMapLayer = $Layers/WaterLayer
@onready var grass_layer: TileMapLayer = $Layers/GrassLayer
@onready var soil_layer: TileMapLayer = $Layers/SoilLayer
@onready var water_patch_layer: TileMapLayer = $Layers/WaterPatchLayer
@onready var objects: Node2D = $Objects
#@onready var day_time_color: CanvasModulate = $Overlay/DayTimeColor
@onready var day_timer: Timer = $Timers/DayTimer
@onready var day_transition_layer: ColorRect = $Overlay/CanvasLayer/DayTransitionLayer
@onready var player: CharacterBody2D = $Objects/Player
@onready var plant_info_container: Control = $Overlay/CanvasLayer/PlantInfoContainer
@onready var shop_ui: Control = $Overlay/CanvasLayer/ShopUI
@onready var rain_floor_particles: GPUParticles2D = $Layers/RainFloorParticles
@onready var rain_sky_particles: GPUParticles2D = $Overlay/RainSkyParticles
@onready var machine_preview_sprite: Sprite2D = $Overlay/MachinePreviewSprite
@onready var blob_timer: Timer = $Timers/BlobTimer
@onready var blob_spawn_positions: Node2D = $BlobSpawnPositions

@export var volume_curve: Curve
@export var daytime_color: Gradient
@export var rain_color: Color
@onready var rain: AudioStreamPlayer = $Music/Rain
@onready var bgm: AudioStreamPlayer = $Music/BGM

var used_cells: Array[Vector2i]

var raining: bool = false:
	set(value):
		raining = value
		rain_floor_particles.emitting = value
		rain_sky_particles.emitting = value
		rain.playing = value

func _ready() -> void:
	SignalHub.tool_use.connect(_on_tool_use)
	SignalHub.diagnose.connect(_on_diagnose)
	SignalHub.death.connect(_on_plant_death)
	SignalHub.day_change.connect(_on_day_change)
	SignalHub.shoot_projectile.connect(_on_shoot_projectile)
	SignalHub.build.connect(_on_build)
	SignalHub.machine_change.connect(_on_machine_change)
	SignalHub.water_plants.connect(_on_water_plants)
	SignalHub.open_shop.connect(_on_open_shop)
	SignalHub.close_shop.connect(_on_close_shop)
	SignalHub.close.connect(_on_close_shop)
	Data.forecast_rain = [true, false].pick_random()
		

func _process(_delta: float) -> void:
	var daytime_point = 1 - (day_timer.time_left / day_timer.wait_time)
	var color = daytime_color.sample(daytime_point).lerp(rain_color, 0.5 if raining else 0.0)
	bgm.volume_db = volume_curve.sample(daytime_point)
	$Overlay/DayTimeColor.color = color
	
	machine_preview_sprite.visible = player.current_state == Enum.State.BUILDING
	machine_preview_sprite.position = player.get_machine_coord() + MACHINE_PREVIEW_TEXTURES[player.current_machine]["offset"]
	

func _on_tool_use(tool: Enum.Tool, pos: Vector2):
	var grid_coord: Vector2i = Vector2i(int(pos.x / Data.TILE_SIZE), int(pos.y / Data.TILE_SIZE))
	grid_coord.x += -1 if pos.x < 0 else 0
	grid_coord.y += -1 if pos.y < 0 else 0
	var has_soil: bool = grid_coord in soil_layer.get_used_cells()
	match tool:
		Enum.Tool.HOE:
			if grass_layer.get_cell_tile_data(grid_coord).get_custom_data("Farmable"):
				soil_layer.set_cells_terrain_connect([grid_coord], 0, 0)
			if raining:
				water_patch_layer.set_cell(grid_coord, 0, Vector2i(randi_range(0, 2), 0))
		Enum.Tool.AXE, Enum.Tool.SWORD:
			for object in get_tree().get_nodes_in_group("Objects"):
				if object.position.distance_to(pos) < 20:
					object.hit(tool)
		Enum.Tool.WATER:
			if has_soil:
				water_patch_layer.set_cell(grid_coord, 0, Vector2i(randi_range(0, 2), 0))
		Enum.Tool.FISH:
			if not grid_coord in grass_layer.get_used_cells():
				player.start_fishing()
		Enum.Tool.SEED:
			if has_soil and grid_coord not in used_cells:
				# This is what the Udemy Course Wanted me to do
				#var selected_item = {
				#	Enum.Seed.TOMATO: Enum.Item.TOMATO,
				#	Enum.Seed.WHEAT: Enum.Item.WHEAT,
				#	Enum.Seed.PUMPKIN: Enum.Item.PUMPKIN,
				#	Enum.Seed.CORN: Enum.Item.CORN,
				#}[player.current_seed]
				
				#if Data.items[selected_item] > 0:
				#	Data.change_item(selected_item, -1)
				#	var plant_resource = PlantResource.new()
				#	plant_resource.setup(player.current_seed, selected_item)
				#	var plant = plant_scene.instantiate()
				#	plant.setup(grid_coord, objects, plant_resource)
				#	used_cells.append(grid_coord)
				#	
				#	var plant_info = plant_info_scene.instantiate()
				#	plant_info.setup(plant_resource)
				#	plant_info_container.add(plant_info)
				
				var plant_resource = PlantResource.new()
				plant_resource.setup(player.current_seed)
				var plant = plant_scene.instantiate()
				plant.setup(grid_coord, objects, plant_resource)
				used_cells.append(grid_coord)
					
				var plant_info = plant_info_scene.instantiate()
				plant_info.setup(plant_resource)
				plant_info_container.add(plant_info)

func _on_diagnose() -> void:
	plant_info_container.visible = not plant_info_container.visible

func _on_plant_death(coord: Vector2i) -> void:
	used_cells.erase(coord)

func _on_day_change() -> void:
	day_restart()

func _on_shoot_projectile(start_position: Vector2, dir: Vector2) -> void:
	var projectile = projectile_scene.instantiate()
	projectile.setup(start_position, dir)
	objects.add_child(projectile)

func _on_build(current_machine: Enum.Machine) -> void:
	if current_machine != Enum.Machine.DELETE:
		var machine = machine_scenes[current_machine].instantiate()
		machine.setup(player.get_machine_coord(), self, objects)
	else:
		for machine in get_tree().get_nodes_in_group("Machines"):
			machine.delete(player.get_machine_coord() / 16)

func _on_machine_change(current_machine: Enum.Machine) -> void:
	machine_preview_sprite.texture = MACHINE_PREVIEW_TEXTURES[current_machine]["texture"]

func _on_water_plants(coord: Vector2i) -> void:
	const SOIL_DIRECTIONS = [
		Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1),
		Vector2i(-1,  0),Vector2i(1,0), Vector2i(-1,  1), 
		Vector2i(0,  1), Vector2i(1,  1)]
	
	for dir in SOIL_DIRECTIONS:
		var cell = coord + dir
		if cell in soil_layer.get_used_cells():
			water_patch_layer.set_cell(cell, 0, Vector2i(randi_range(0,2), 0))
		
func _on_open_shop(shop_type: Enum.Shop) -> void:
	shop_ui.reveal(shop_type)
	player.current_state = Enum.State.SHOP

func _on_close_shop() -> void:
	shop_ui.hide()
	player.current_state = Enum.State.DEFAULT

func day_restart() -> void:
	var tween = create_tween()
	tween.tween_property(day_transition_layer.material, "shader_parameter/progress", 1.0, 1.0)
	tween.tween_interval(0.5)
	tween.tween_callback(level_restart)
	tween.tween_property(day_transition_layer.material, "shader_parameter/progress", 0.0, 1.0)

func level_restart():
	for plant in get_tree().get_nodes_in_group("Plants"):
		plant.grow(plant.coord in water_patch_layer.get_used_cells())
	water_patch_layer.clear()
	plant_info_container.update_all()
	
	raining = Data.forecast_rain
	Data.forecast_rain = [true, false].pick_random()
	
	if raining:
		for grid_coord in soil_layer.get_used_cells():
			water_patch_layer.set_cell(grid_coord, 0, Vector2i(randi_range(0,2), 0))
	
	day_timer.start()
	for object in get_tree().get_nodes_in_group("Objects"):
		if "reset" in object:
			object.reset()


func _on_blob_timer_timeout() -> void:
	var plants = get_tree().get_nodes_in_group("plants")
	if plants:
		var blob = blob_scene.instantiate()
		blob.setup(blob_spawn_positions.get_children().pick_random().position, plants.pick_random(), objects)
	
