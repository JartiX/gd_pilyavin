extends Node2D


enum RandomType {
	Random,
	Perlin,
	Kruskal
}

const TREES: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(3, 0)]

@export var size: Vector2i = Vector2i(10, 10)
@export var random_type: RandomType = RandomType.Random
@export var creature: PackedScene = null
@export var ncreatures: int = 1

@onready var water: TileMapLayer = $Water
@onready var ground: TileMapLayer = $Ground
@onready var decorations: TileMapLayer = $Decorations

var map: Array[Array]


func _place_character(character: CharacterBody2D) -> void:
	var cell := MapGen._get_random_free_cell(map)
	if cell != Vector2i(-1, -1):
		character.global_position = ground.to_global(ground.map_to_local(cell))
	else:
		character.global_position = ground.global_position

func _ready() -> void:
	match random_type:
		RandomType.Random:
			map = MapGen._random(size)
			MapGen._decorate(map, 0.2)
		RandomType.Perlin:
			map = MapGen._perlin_map(size)
		RandomType.Kruskal:
			map = MapGen._kruskal_map(size)
	_render(map)


func _render(rows: Array[Array]) -> void:
	water.clear()
	ground.clear()
	decorations.clear()
	var ground_cells: Array[Vector2i] = []
	for y in rows.size():
		for x in rows[y].size():
			var cell := Vector2i(x, y)
			water.set_cell(cell, 0, Vector2i.ZERO)
			if rows[y][x] > 0:
				ground_cells.append(cell)
			if rows[y][x] == 2:
				decorations.set_cell(cell, 0, TREES.pick_random())
	ground.set_cells_terrain_connect(ground_cells, 0, 0, false)
