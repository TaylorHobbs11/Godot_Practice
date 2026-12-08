extends Node

signal tool_use(tool: Enum.Tool, position: Vector2)




func emit_tool_use(tool: Enum.Tool, position: Vector2) -> void:
	tool_use.emit(tool, position)
