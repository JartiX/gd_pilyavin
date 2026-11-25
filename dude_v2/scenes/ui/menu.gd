extends Node2D

signal level_changed(value)


@onready var level_options: OptionButton = $CenterContainer/VBoxContainer/OptionButton

@onready var resume_button: Button = $CenterContainer/VBoxContainer/ResumeButton

@onready var slider: HSlider = $CenterContainer/VBoxContainer/Volume/HSlider


func _unpause():
	get_tree().paused = false
	hide()

func _on_exit():
	get_tree().quit()
	
	
func _on_volume_changed(value: float):
	var bus = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))


func get_settings() -> Dictionary:
	var settings: Dictionary = {
		"volume": slider.value
	}
	return settings

func set_settings(settings):
	var volume = settings.get("volume", 1.0)
	slider.value = volume
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func update_levels(levels: Array):
	for level in levels:
		level_options.add_item(level)
		

func on_level_button(value):
	_unpause()
	level_changed.emit(level_options.get_item_text(value))
	
