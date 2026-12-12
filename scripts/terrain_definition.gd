extends Resource
class_name TerrainDefinition

@export var terrain_name: String = "New Terrain"
@export var atlas_coords: Vector2i = Vector2i.ZERO

@export_range(-1.0, 1.0, 0.01)
var minimum_noise_value: float = -1.0
