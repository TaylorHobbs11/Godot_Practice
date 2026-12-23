extends Node

signal tool_use(tool: Enum.Tool, position: Vector2)
signal diagnose
signal death(coord: Vector2i)
signal day_change
signal shoot_projectile(start_position: Vector2, direction: Vector2)
signal build(current_machine: Enum.Machine)
signal machine_change
signal water_plants(coord: Vector2i)
signal open_shop(shop_type: Enum.Shop)
signal close_shop
signal press(shop_type: Enum.Shop)
signal close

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

func emit_build(current_machine: Enum.Machine) -> void:
	build.emit(current_machine)

func emit_machine_change(current_machine: Enum.Machine) -> void:
	machine_change.emit(current_machine)

func emit_water_plants(coord: Vector2i) -> void:
	water_plants.emit(coord)

func emit_open_shop(shop_type: Enum.Shop) -> void:
	open_shop.emit(shop_type)

func emit_close_shop() -> void:
	close_shop.emit()

func emit_press(shop_type: Enum.Shop) -> void:
	press.emit(shop_type)

func emit_close() -> void:
	close.emit()
