extends Node2D


var plant_scene: PackedScene = preload("uid://boqy2w11hcfuy")

@onready var water_layer: TileMapLayer = $Layers/WaterLayer
@onready var grass_layer: TileMapLayer = $Layers/GrassLayer
@onready var soil_layer: TileMapLayer = $Layers/SoilLayer
@onready var water_patch_layer: TileMapLayer = $Layers/WaterPatchLayer
@onready var objects: Node2D = $Objects
#@onready var day_time_color: CanvasModulate = $Overlay/DayTimeColor
@onready var day_timer: Timer = $Timers/DayTimer
@onready var day_transition_layer: ColorRect = $Overlay/CanvasLayer/DayTransitionLayer

@export var daytime_color: Gradient

var used_cells: Array[Vector2i]


func _ready() -> void:
	SignalHub.tool_use.connect(_on_tool_use)

func _process(_delta: float) -> void:
	var daytime_point = 1 - (day_timer.time_left / day_timer.wait_time)
	var color = daytime_color.sample(daytime_point)
	$Overlay/DayTimeColor.color = color
	if Input.is_action_just_pressed("day_change"):
		day_restart()
	

func _on_tool_use(tool: Enum.Tool, pos: Vector2):
	var grid_coord: Vector2i = Vector2i(int(pos.x / Data.TILE_SIZE), int(pos.y / Data.TILE_SIZE))
	grid_coord.x += -1 if pos.x < 0 else 0
	grid_coord.y += -1 if pos.y < 0 else 0
	var has_soil: bool = grid_coord in soil_layer.get_used_cells()
	match tool:
		Enum.Tool.HOE:
			print(grid_coord)
			if grass_layer.get_cell_tile_data(grid_coord).get_custom_data("Farmable"):
				soil_layer.set_cells_terrain_connect([grid_coord], 0, 0)
		Enum.Tool.AXE, Enum.Tool.SWORD:
			for object in get_tree().get_nodes_in_group("Objects"):
				if object.position.distance_to(pos) < 20:
					object.hit(tool)
		Enum.Tool.WATER:
			if has_soil:
				water_patch_layer.set_cell(grid_coord, 0, Vector2i(randi_range(0, 2), 0))
		Enum.Tool.FISH:
			if not grid_coord in grass_layer.get_used_cells():
				print("fishing")
		Enum.Tool.SEED:
			if has_soil and grid_coord not in used_cells:
				var plant = plant_scene.instantiate()
				plant.setup(grid_coord, objects)
				used_cells.append(grid_coord)

func day_restart() -> void:
	var tween = create_tween()
	tween.tween_property(day_transition_layer.material, "shader_parameter/progress", 1.0, 1.0)
	tween.tween_interval(0.5)
	tween.tween_callback(level_restart)
	tween.tween_property(day_transition_layer.material, "shader_parameter/progress", 0.0, 1.0)

func level_restart():
	day_timer.start()
	for object in get_tree().get_nodes_in_group("Objects"):
		if "reset" in object:
			object.reset()
