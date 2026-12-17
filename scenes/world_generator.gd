extends Node

@export var chunk_scene: PackedScene
@export var chunk_size: int = 32
@export var generation_radius: int = 1
@export var source_id: int = 1
@export var noise_frequency: float = 0.05
@export var world_seed: int = 12345
@export var terrain_types: Array[TerrainDefinition] = []
@export var camera: Camera2D
@export var tile_size: int = 15

@onready var chunks: Node2D = $Chunks

var world_generation_enabled := true
var loaded_chunks: Dictionary = {}
var last_min_chunk: Vector2i
var last_max_chunk: Vector2i
var chunk_range_initialized := false


func _process(_delta):
	if world_generation_enabled:
		update_visible_chunks()

func generate_world():
	world_generation_enabled = true
	world_seed = randi()
	
	delete_world()
	
	world_generation_enabled = true
	chunk_range_initialized = false
	update_visible_chunks()

func delete_world():
	world_generation_enabled = false
	for chunk in chunks.get_children():
		chunk.queue_free()

	loaded_chunks.clear()
	chunk_range_initialized = false

func place_tile_at_world_position(world_pos: Vector2, atlas_coords: Vector2i):
	var chunk_coords = Vector2i(
		floori(world_pos.x / (chunk_size * tile_size)),
		floori(world_pos.y / (chunk_size * tile_size))
		)

	if not loaded_chunks.has(chunk_coords):
		var new_chunk = chunk_scene.instantiate()
		chunks.add_child(new_chunk)
		new_chunk.position = Vector2(
			chunk_coords.x * chunk_size * tile_size,
			chunk_coords.y * chunk_size * tile_size
		)

		loaded_chunks[chunk_coords] = new_chunk
		
	var chunk = loaded_chunks[chunk_coords]
	var tile_pos = chunk.ground.local_to_map(
		chunk.ground.to_local(world_pos)
	)

	chunk.ground.set_cell(tile_pos, source_id, atlas_coords)

func break_tile_at_world_position(world_pos: Vector2):
	var chunk_coords = Vector2i(
		 floori(world_pos.x / (chunk_size * tile_size)),
		floori(world_pos.y / (chunk_size * tile_size))
	)

	if not loaded_chunks.has(chunk_coords):
		return

	var chunk = loaded_chunks[chunk_coords]
	var tile_pos = chunk.ground.local_to_map(
		chunk.ground.to_local(world_pos)
	)

	chunk.ground.erase_cell(tile_pos)

func update_visible_chunks():
	var chunk_range = get_visible_chunk_range()
	var min_chunk = chunk_range[0]
	var max_chunk = chunk_range[1]
	
	if chunk_range_initialized:
		if min_chunk == last_min_chunk and max_chunk == last_max_chunk:
			return
	
	last_min_chunk = min_chunk
	last_max_chunk = max_chunk
	chunk_range_initialized = true
	
	for x in range(min_chunk.x, max_chunk.x + 1):
		for y in range(min_chunk.y, max_chunk.y + 1):
			generate_chunk(Vector2i(x, y))

func get_visible_chunk_range() -> Array[Vector2i]:
	#get the game window size
	var viewport_size = get_viewport().get_visible_rect().size
	#calculate how much of the world the camera can see
	var half_view_size = viewport_size / camera.zoom / 2.0

	var world_min = camera.global_position - half_view_size
	var world_max = camera.global_position + half_view_size
	
	var chunk_pixel_size = chunk_size * tile_size
	
	#convert world positions to chunk coords
	var min_chunk = Vector2i(
		floori(world_min.x / chunk_pixel_size),
		floori(world_min.y / chunk_pixel_size)
	)
	var max_chunk = Vector2i(
		floori(world_max.x / chunk_pixel_size),
		floori(world_max.y / chunk_pixel_size)
	)
	
	return [min_chunk, max_chunk]

func generate_chunk(chunk_coords: Vector2i):
	if loaded_chunks.has(chunk_coords):
		return
	var new_chunk = chunk_scene.instantiate()
	chunks.add_child(new_chunk)
	
	new_chunk.position = Vector2(
		chunk_coords.x * chunk_size * tile_size,
		chunk_coords.y * chunk_size * tile_size
	)
	
	new_chunk.generate(chunk_coords,world_seed,noise_frequency,terrain_types,source_id)
	
	loaded_chunks[chunk_coords] = new_chunk

func _unhandled_input(event):
	if event.is_action_pressed("generate_world"):
		generate_world()

	elif event.is_action_pressed("delete_world"):
		delete_world()
