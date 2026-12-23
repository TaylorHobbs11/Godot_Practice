extends Control

@onready var label: Label = $PanelContainer/MarginContainer/Label

func set_text(txt: String = "") -> void:
	label.text = txt
