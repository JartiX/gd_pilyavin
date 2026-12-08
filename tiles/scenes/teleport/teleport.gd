extends Node2D

@export var destination: String = ""

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var entered = false
var timer: SceneTreeTimer = null

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		entered = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		if timer:
			timer.timeout.disconnect(_teleport)
			timer = null
		entered = false
		sprite.stop()

func _teleport():
	timer = null
	GameWorld._load_level(destination)

func _process(_delta: float) -> void:
	if entered and Input.is_action_just_pressed(&"action") and not sprite.is_playing() and sprite.frame == 0:
		sprite.play(&"open")
		if destination:
			timer = get_tree().create_timer(1.5)
			timer.timeout.connect(_teleport)
