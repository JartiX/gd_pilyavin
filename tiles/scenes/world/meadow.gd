extends Node2D

@onready var marker: Marker2D = $Spawn


func _place_character(character: CharacterBody2D):
	character.global_position = marker.global_position

func _ready() -> void:
	pass
		


func _process(delta: float) -> void:
	pass
