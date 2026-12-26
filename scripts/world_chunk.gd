extends Node2D

@export var chunk_size: int = 32

@onready var ground: TileMapLayer = $Ground

func generate(
	chunk_coords: Vector2i,
	world_seed: int,
	temperature_frequency: float,
	humidity_frequency: float,
	biome_types: Array[BiomeDefinition],
	source_id: int
):
	var temperature_noise = FastNoiseLite.new()
	temperature_noise.seed = world_seed
	temperature_noise.frequency = temperature_frequency
	
	var humidity_noise = FastNoiseLite.new()
	humidity_noise.seed = world_seed + 1
	humidity_noise.frequency = humidity_frequency
	
	for x in range(chunk_size):
		for y in range(chunk_size):
			#convert local coordinates into world coordinates.
			var world_x = chunk_coords.x * chunk_size + x
			var world_y = chunk_coords.y * chunk_size + y

			var noise_value = temperature_noise.get_noise_2d(world_x, world_y)
			var temperature = temperature_noise.get_noise_2d(world_x, world_y)
			var humidity = humidity_noise.get_noise_2d(world_x, world_y)
			var biome = get_biome_for_climate(temperature, humidity, biome_types)
			if biome != null:
				ground.set_cell(Vector2i(x, y),source_id,biome.atlas_coords)

func get_biome_for_climate(temperature: float, humidity: float, biome_types: Array[BiomeDefinition]) -> BiomeDefinition:
	for biome in biome_types:
		var temperature_matches = (
			temperature >= biome.minimum_temperature and temperature < biome.maximum_temperature
		)
		var humidity_matches = (
			humidity >= biome.minimum_humidity and humidity < biome.maximum_humidity
		)
		
		if temperature_matches and humidity_matches:
			return biome
		
		if temperature == 1.0 and biome.maximum_temperature == 1.0:
			if humidity_matches:
				return biome
		
		if humidity == 1.0 and biome.maximum_humidity == 1.0:
			if temperature_matches:
				return biome
				
		if temperature == 1.0 and humidity == 1.0:
			if biome.maximum_temperature == 1.0 and biome.maximum_humidity == 1.0:
				return biome
	return null
