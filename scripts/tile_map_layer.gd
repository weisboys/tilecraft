extends TileMapLayer

@export var source_id: int = 0
@export var tile_atlas_coords: Vector2i = Vector2i(0,0)
@onready var preview_layer = $"../PreviewLayer"
@export var number_of_tiles := 10

@export var world_width: int = 100
@export var world_height: int = 100
@export var world_ground_atlas_coords: Vector2i = Vector2i(0,0)
@export var noise_frequency: float = 0.1 #0.05
@export var terrain_types: Array[TerrainDefinition] = []

var terrain_noise = FastNoiseLite.new()

var tiles: Array[Vector2i] = []

func _ready():
	for i in range(number_of_tiles):
		tiles.append(Vector2i(i,0))
	preview_layer.modulate = Color(1, 1, 1, 0.5)

var selected_tile = 0
var last_preview_tile: Vector2i

func _process(_delta):
	var mouse_pos = get_global_mouse_position()
	var tile_pos: Vector2i = local_to_map(to_local(mouse_pos))

	if tile_pos != last_preview_tile:
		preview_layer.erase_cell(last_preview_tile)
		preview_layer.set_cell(tile_pos,source_id,tile_atlas_coords)
		last_preview_tile = tile_pos

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		set_cell(tile_pos, source_id, tile_atlas_coords)
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		set_cell(tile_pos, -1)

func update_selected_tile():
		tile_atlas_coords = tiles[selected_tile]
		preview_layer.set_cell(last_preview_tile, source_id, tile_atlas_coords)

func _unhandled_input(event):
	if event.is_action_pressed("select_next_tile"):
		selected_tile += 1

		if selected_tile >= tiles.size():
			selected_tile = 0
		
		update_selected_tile()

	elif event.is_action_pressed("select_previous_tile"):
		selected_tile -= 1

		if selected_tile < 0:
			selected_tile = tiles.size() - 1
	
		update_selected_tile()

	elif event.is_action_pressed("delete_world"):
		delete_world()
		
	elif event.is_action_pressed("generate_world"):
		generate_world()

func delete_world():
	clear()

func get_terrain_for_noise(noise_value: float) -> TerrainDefinition:
#1. Start with no selected terrain. 2. Loop through every TerrainDefinition 3. Check noise value 4. If multiple terrains qualify, select the highest minimum noise value. 5. Return selected terrain
	var selected_terrain: TerrainDefinition = null
	
	for terrain in terrain_types:
		if noise_value >= terrain.minimum_noise_value:
			if selected_terrain == null:
				selected_terrain = terrain
			elif terrain.minimum_noise_value > selected_terrain.minimum_noise_value:
				selected_terrain = terrain
	return selected_terrain
	
func generate_world():
	delete_world()
	
	if terrain_types.is_empty():
		push_error("No terrain types have been assigned")
		return
	
	terrain_noise.seed = randi()
	terrain_noise.frequency = noise_frequency
	
	var start_x = -int(world_width / 2)
	var start_y = -int(world_height / 2)
	
	for x in range(start_x, start_x + world_width):
		for y in range(start_y, start_y + world_height):
			var noise_value = terrain_noise.get_noise_2d(x, y)
			var terrain = get_terrain_for_noise((noise_value))
			if terrain != null:
				set_cell(Vector2i(x, y), source_id, terrain.atlas_coords)
