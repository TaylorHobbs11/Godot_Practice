extends StaticBody2D


func interact(_player: CharacterBody2D) -> void:
	SignalHub.emit_day_change()
