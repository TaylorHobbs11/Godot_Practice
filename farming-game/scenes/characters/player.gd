extends CharacterBody2D

const GROUP_NAME: String = "Player"

@onready var animation_tree: AnimationTree = $Animation/AnimationTree
@onready var move_state_machine = $Animation/AnimationTree.get("parameters/MoveStateMachine/playback")
@onready var tool_state_machine = $Animation/AnimationTree.get("parameters/ToolStateMachine/playback")
@onready var tool_ui: Control = $ToolUI
@onready var ray_cast_2d: RayCast2D = $RayCast2D
@onready var fishing_game: Node2D = $FishingGame
@onready var sprite_2d: Sprite2D = $Sprite2D
@onready var tool_sounds = {
	Enum.Tool.AXE: $Sounds/Axe,
	Enum.Tool.SWORD: $Sounds/Axe,
	Enum.Tool.FISH: $Sounds/Fish,
	Enum.Tool.HOE: $Sounds/Hoe,
	Enum.Tool.SEED: $Sounds/Seed,
	Enum.Tool.WATER: $Sounds/Water
}
@onready var step_timer: Timer = $Sounds/StepTimer
@onready var step: AudioStreamPlayer2D = $Sounds/Step



var current_tool: Enum.Tool = Enum.Tool.AXE
var current_seed: Enum.Seed = Enum.Seed.TOMATO
var current_style: Enum.Style 
var current_state: Enum.State
var current_machine: Enum.Machine

var direction: Vector2
var last_direction: Vector2
var move_speed: float = 50.0

var can_move: bool = true


func _enter_tree() -> void:
	add_to_group(GROUP_NAME)

func _physics_process(_delta: float) -> void:
	match current_state:
		Enum.State.DEFAULT:
			if can_move:
				get_basic_input()
				move()
				animate()
		Enum.State.FISHING:
			get_fishing_input()
		Enum.State.BUILDING:
			get_building_input()
			move()
			animate()
		Enum.State.SHOP:
			get_shopping_input()
	
	if direction:
		last_direction = direction
		var ray_y = int(direction.y) if not direction.x else 0
		ray_cast_2d.target_position = Vector2(direction.x,ray_y).normalized() * 20
		if not step_timer.time_left:
			step_timer.start()
	else:
		step_timer.stop()
	
func get_basic_input() -> void:
	if Input.is_action_just_pressed("tool_forward") or Input.is_action_just_pressed("tool_backward"):
		var tool_direction = Input.get_axis("tool_backward", "tool_forward")
		current_tool = posmod(current_tool + int(tool_direction), Enum.Tool.size()) as Enum.Tool
		tool_ui.reveal(true)
		get_tree().get_first_node_in_group("ResourceUI").visible = current_tool == Enum.Tool.SEED

	if Input.is_action_just_pressed("seed_forward"):
		current_seed = posmod(current_seed + 1, Enum.Seed.size()) as Enum.Seed
		tool_ui.reveal(false)
	
	if Input.is_action_just_pressed("action"):
		if not ray_cast_2d.get_collider():
			tool_state_machine.travel(Data.TOOL_STATE_ANIMATIONS[current_tool])
			animation_tree.set("parameters/ToolOneShot/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
		else:
			ray_cast_2d.get_collider().interact(self)	
		
	if Input.is_action_just_pressed("diagnose"):
		SignalHub.emit_diagnose()
	
	if Input.is_action_just_pressed("style_toggle"):
		current_style = posmod(current_style + 1, Data.unlocked_styles.size()) as Enum.Style
		sprite_2d.texture = Data.PLAYER_SKINS[current_style]
	
	if Input.is_action_just_pressed("build"):
		current_state = Enum.State.BUILDING

func get_fishing_input() -> void:
	if Input.is_action_just_pressed('action'):
		fishing_game.move_bar()

func start_fishing() -> void:
	fishing_game.reveal()
	current_state = Enum.State.FISHING
	animation_tree.set("parameters/FishBlend/blend_amount", 1)

func stop_fishing():
	can_move = true
	current_state = Enum.State.DEFAULT
	animation_tree.set("parameters/FishBlend/blend_amount", 0)
		
func get_building_input() -> void:
	if Input.is_action_just_pressed("build"):
		current_state = Enum.State.DEFAULT
	
	if Input.is_action_just_pressed("tool_forward") or Input.is_action_just_pressed("tool_backward"):
		var tool_direction = Input.get_axis("tool_backward", "tool_forward")
		current_machine = posmod(current_machine + int(tool_direction), Data.unlocked_machines.size()) as Enum.Machine
		SignalHub.emit_machine_change(current_machine)
	
	if Input.is_action_just_pressed("action"):
		SignalHub.emit_build(current_machine)

func get_shopping_input() -> void:
	if Input.is_action_just_pressed("ui_cancel"):
		SignalHub.emit_close_shop()
		get_tree().get_first_node_in_group("ResourceUI").hide()


func move() -> void:
	direction = Input.get_vector("left", "right", "up", "down")
	velocity = direction * move_speed
	move_and_slide()

func animate() -> void:
	if direction:
		move_state_machine.travel("Walk")
		var direction_animation = Vector2(round(direction.x), round(direction.y))
		animation_tree.set("parameters/MoveStateMachine/Walk/blend_position", direction_animation)
		animation_tree.set("parameters/MoveStateMachine/Idle/blend_position", direction_animation)
		animation_tree.set("parameters/FishIdleBlend/blend_position", direction_animation)
		for animation in Data.TOOL_STATE_ANIMATIONS.values():
			var animation_name: String = "parameters/ToolStateMachine/" + animation + "/blend_position"
			animation_tree.set(animation_name, direction_animation)
	else:
		move_state_machine.travel("Idle")

func tool_use_emit() -> void:
	SignalHub.emit_tool_use(current_tool, position + direction * 16 + Vector2(0,4))
	tool_sounds[current_tool].play()

func _on_animation_tree_animation_finished(_anim_name: StringName) -> void:
	can_move = true


func _on_animation_tree_animation_started(_anim_name: StringName) -> void:
	can_move = false

func get_machine_coord() -> Vector2i:
	var pos = position + last_direction * 20 + Vector2(0,8)
	var coord = Vector2i(pos.x/ Data.TILE_SIZE, pos.y / Data.TILE_SIZE)
	coord.x += -1 if pos.x < 0 else 0
	coord.y += -1 if pos.y < 0 else 0
	return coord * Data.TILE_SIZE + Vector2i(8,8)


func _on_step_timer_timeout() -> void:
	step.play()
