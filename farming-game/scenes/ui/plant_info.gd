extends PanelContainer

var new_resource: PlantResource

func setup(plant_resource: PlantResource) -> void:
	new_resource = plant_resource
	$HBoxContainer/IconTexture.texture = plant_resource.icon_texture
	$HBoxContainer/VBoxContainer/NameLabel.text = plant_resource.plant_name
	$HBoxContainer/VBoxContainer/GrowthBar.max_value = plant_resource.h_frames
	$HBoxContainer/VBoxContainer/GrowthBar.value = plant_resource.age
	$HBoxContainer/VBoxContainer/GrowthBar.step = plant_resource.grow_speed
	$HBoxContainer/VBoxContainer/DecayBar.max_value = plant_resource.death_max
	$HBoxContainer/VBoxContainer/DecayBar.value = plant_resource.death_count
	new_resource.connect("changed", update)

func update():
	$HBoxContainer/VBoxContainer/GrowthBar.value = new_resource.age
	$HBoxContainer/VBoxContainer/DecayBar.value = new_resource.death_count
	if new_resource.death_count >= new_resource.death_max:
		queue_free()
