extends Node

@export var chunk_scene: PackedScene
@export var chunk_size: int = 32
@export var generation_radius: int = 1

@export var source_id: int = 1
@export var noise_frequency: float = 0.05
@export var world_seed: int = 12345
@export var terrain_types: Array[TerrainDefinition] = []

@onready var chunks: Node2D = $Chunks

var loaded_chunks: Dictionary = {}

func generate_world():
	print("generating world")
	print("chunk scene: ", chunk_scene)
	print("terrain types: ", terrain_types.size())
	var center_chunk = Vector2i(
		floori($"/root/game/Camera2D".global_position.x / (chunk_size * 15)),
		floori($"/root/game/Camera2D".global_position.y / (chunk_size * 15))
	)
	
	print("center chunk: ", center_chunk)
	
	for x in range(center_chunk.x - generation_radius, center_chunk.x + generation_radius + 1):
		for y in range(center_chunk.y - generation_radius, center_chunk.y + generation_radius + 1):
			var chunk_coords = Vector2i(x, y)
			
			print("creating chunk: ", chunk_coords)
			
			if loaded_chunks.has(chunk_coords):
				continue

			var new_chunk = chunk_scene.instantiate()
			chunks.add_child(new_chunk)

			new_chunk.position = Vector2(
				x * chunk_size * 15,
				y * chunk_size * 15
			)

			new_chunk.generate(
				chunk_coords,
				world_seed,
				noise_frequency,
				terrain_types,
				source_id
			)
			print("source ID: ", source_id)
			print("tileSet has source: ", new_chunk.ground.tile_set.has_source(source_id))
			print("first tile source: ", new_chunk.ground.get_cell_source_id(Vector2i(0, 0)))
			print("first tile atlas: ", new_chunk.ground.get_cell_atlas_coords(Vector2i(0, 0)))
			print("tiles generated: ", new_chunk.ground.get_used_cells().size())
			loaded_chunks[chunk_coords] = new_chunk
			print("generation finished")

func delete_world():
	for chunk in chunks.get_children():
		chunk.queue_free()

	loaded_chunks.clear()
	print("world deleted")

func place_tile_at_world_position(world_pos: Vector2, atlas_coords: Vector2i):
	var chunk_coords = Vector2i(
		floori(world_pos.x / (chunk_size * 15)),
		floori(world_pos.y / (chunk_size * 15))
		)

	if not loaded_chunks.has(chunk_coords):
		return

	var chunk = loaded_chunks[chunk_coords]
	var tile_pos = chunk.ground.local_to_map(
		chunk.ground.to_local(world_pos)
	)

	chunk.ground.set_cell(tile_pos, source_id, atlas_coords)

func break_tile_at_world_position(world_pos: Vector2):
	var chunk_coords = Vector2i(
		 floori(world_pos.x / (chunk_size * 15)),
		floori(world_pos.y / (chunk_size * 15))
	)

	if not loaded_chunks.has(chunk_coords):
		return

	var chunk = loaded_chunks[chunk_coords]
	var tile_pos = chunk.ground.local_to_map(
		chunk.ground.to_local(world_pos)
	)

	chunk.ground.erase_cell(tile_pos)

func _unhandled_input(event):
	if event.is_action_pressed("generate_world"):
		generate_world()

	elif event.is_action_pressed("delete_world"):
		delete_world()
