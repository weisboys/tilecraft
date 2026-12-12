extends Node2D

@export var chunk_size: int = 32

@onready var ground: TileMapLayer = $Ground

func generate(
	chunk_coords: Vector2i,
	world_seed: int,
	noise_frequency: float,
	terrain_types: Array[TerrainDefinition],
	source_id: int
):
	var terrain_noise = FastNoiseLite.new()
	terrain_noise.seed = world_seed
	terrain_noise.frequency = noise_frequency

	for x in range(chunk_size):
		for y in range(chunk_size):
			#convert local coordinates into world coordinates.
			var world_x = chunk_coords.x * chunk_size + x
			var world_y = chunk_coords.y * chunk_size + y

			var noise_value = terrain_noise.get_noise_2d(world_x, world_y)
			var terrain = get_terrain_for_noise(noise_value, terrain_types)

			if terrain != null:
				ground.set_cell(
					Vector2i(x, y),
					source_id,
					terrain.atlas_coords
				)

func get_terrain_for_noise(
	noise_value: float,
	terrain_types: Array[TerrainDefinition]
) -> TerrainDefinition:

	var selected_terrain: TerrainDefinition = null

	for terrain in terrain_types:
		if noise_value >= terrain.minimum_noise_value:
			if selected_terrain == null:
				selected_terrain = terrain
			elif terrain.minimum_noise_value > selected_terrain.minimum_noise_value:
				selected_terrain = terrain

	return selected_terrain
