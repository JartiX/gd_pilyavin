extends Node2D

signal fell

var camera: Camera2D
var player: CharacterBody2D

@onready var platforms = $Platforms

@export var platform_scene: PackedScene
@export var offscreen_distance: float = 300.
@export var min_gap: float = 130.
@export var max_gap: float = 180.
@export var min_y: float = 300.
@export var max_y: float = 500.
@export var finish_distance: float = 2400.

var spawned: Array[Node] = []
var right_x = 0.
var elapsed = 0.
var difficulty = 0.

func _physics_process(delta: float) -> void:
	if not is_instance_valid(camera) or not platform_scene:
		return
	elapsed += delta
	difficulty = minf(elapsed / 90., 1.)
	if player.global_position.y > global_position.y + 800:
		fell.emit()
		return
	$Finish/Sprite2D.frame = int(elapsed * 8) % 17
	var screen_size = get_viewport_rect().size
	var camera_pos = camera.get_screen_center_position()
	var half_w = screen_size.x / 2
	var left_edge = camera_pos.x - half_w
	var right_edge = camera_pos.x + half_w
	while right_x < minf(right_edge + offscreen_distance, finish_distance):
		var x = minf(right_x + randf_range(min_gap, max_gap) + difficulty * 60, finish_distance)
		var y = clampf(spawned[-1].get_meta("base_y") + randf_range(-40, 40), min_y, max_y)
		create_platform(x, y)
		if x == finish_distance:
			$Finish.position = Vector2(x, y - 56)
			$Finish.monitoring = true
			$Finish.show()

	for i in range(spawned.size()-1,-1,-1):
		var platform = spawned[i]
		if platform.position.x < left_edge - offscreen_distance:
			platform.queue_free()
			spawned.remove_at(i)
		elif platform.position.x != $Spawn.position.x and platform.position.x != finish_distance:
			platform.position.y = platform.get_meta("base_y") + sin(elapsed * (1 + difficulty) + platform.position.x) * lerpf(12, 30, difficulty)

func create_platform(x: float, y: float):
	if not platform_scene:
		return
	var platform = platform_scene.instantiate()
	platform.position = Vector2(x, y)
	platform.set_meta("base_y", y)
	platforms.add_child(platform)
	spawned.append(platform)
	right_x = x

func restart():
	for platform in spawned:
		platforms.remove_child(platform)
		platform.queue_free()
	spawned.clear()
	$Finish.monitoring = false
	$Finish.hide()
	create_platform($Spawn.position.x, $Spawn.position.y + 50)
	player.global_position = $Spawn.global_position
	player.velocity = Vector2.ZERO
	player.double_jump = true
	player.bounce_delay = 0
	player.set_state(player.State.IDLE)
	player.step_player.stop()
	camera.reset_smoothing()
	camera.force_update_scroll()

func _on_finish_body_entered(body: Node2D):
	if body == player:
		restart.call_deferred()
