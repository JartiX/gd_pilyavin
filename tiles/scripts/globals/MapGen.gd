extends Node


func _empty_map(size: Vector2i) -> Array[Array]:
	var map: Array[Array] = []
	for _y in size.y:
		var row: Array = []
		row.resize(maxi(size.x, 0))
		row.fill(0)
		map.append(row)
	return map

func _random(size: Vector2i) -> Array[Array]:
	var map := _empty_map(size)
	for y in size.y:
		for x in size.x:
			if randf() < 0.8:
				map[y][x] = 1
	return map

func _perlin_map(size: Vector2i) -> Array[Array]:
	var map := _empty_map(size)
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.seed = randi()
	noise.frequency = 0.07
	for y in size.y:
		for x in size.x:
			if noise.get_noise_2d(x, y) >= 0.0:
				map[y][x] = 1
	return map

func _kruskal_map(size: Vector2i) -> Array[Array]:
	var map := _empty_map(size)
	if size.x < 4 or size.y < 4:
		for row in map:
			row.fill(1)
		return map

	var parents: Dictionary[Vector2i, Vector2i] = {}
	var edges: Array[Array] = []
	for y in range(1, size.y - 2, 3):
		for x in range(1, size.x - 2, 3):
			var room := Vector2i(x, y)
			parents[room] = room
			_carve_square(map, room)
			if x + 3 < size.x - 2:
				edges.append([room, Vector2i.RIGHT])
			if y + 3 < size.y - 2:
				edges.append([room, Vector2i.DOWN])

	edges.shuffle()
	for edge in edges:
		var room: Vector2i = edge[0]
		var direction: Vector2i = edge[1]
		var first := _find_room(parents, room)
		var second := _find_room(parents, room + 3 * direction)
		if first != second:
			parents[second] = first
			_carve_square(map, room + direction)
	return map

func _carve_square(map: Array[Array], cell: Vector2i) -> void:
	for y in range(cell.y, cell.y + 2):
		for x in range(cell.x, cell.x + 2):
			map[y][x] = 1

func _find_room(parents: Dictionary[Vector2i, Vector2i], room: Vector2i) -> Vector2i:
	while parents[room] != room:
		parents[room] = parents[parents[room]]
		room = parents[room]
	return room

func _decorate(map: Array[Array], chance: float) -> void:
	for y in range(1, map.size() - 1):
		for x in range(1, map[y].size() - 1):
			if (map[y][x] == 1 and map[y - 1][x] == 1 and map[y + 1][x] == 1
					and map[y][x - 1] == 1 and map[y][x + 1] == 1 and randf() < chance):
				map[y][x] = 2

func _get_random_free_cell(map: Array[Array]) -> Vector2i:
	var free_cells: Array[Vector2i] = []
	for y in map.size():
		for x in map[y].size():
			if map[y][x] == 1:
				free_cells.append(Vector2i(x, y))
	if free_cells.is_empty():
		return Vector2i(-1, -1)
	return free_cells.pick_random()

func _ready() -> void:
	pass # Replace with function body.


func _process(delta: float) -> void:
	pass
