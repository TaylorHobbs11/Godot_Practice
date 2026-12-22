extends Node

signal tool_use(tool: Enum.Tool, position: Vector2)
signal diagnose
signal death(coord: Vector2i)
signal day_change
signal shoot_projectile(start_position: Vector2, direction: Vector2)


func emit_tool_use(tool: Enum.Tool, position: Vector2) -> void:
	tool_use.emit(tool, position)

func emit_diagnose() -> void:
	diagnose.emit()

func emit_death(coord: Vector2i) -> void:
	death.emit(coord)

func emit_day_change() -> void:
	day_change.emit()

func emit_shoot_projectile(start_position: Vector2, direction: Vector2) -> void:
	shoot_projectile.emit(start_position, direction)
