extends TileMapLayer

@export var source_id: int = 0
@export var tile_atlas_coords: Vector2i = Vector2i(0,0)
@onready var preview_layer = $"../PreviewLayer"
@export var number_of_tiles := 10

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

	#update the tile preview.
	if tile_pos != last_preview_tile:
		preview_layer.erase_cell(last_preview_tile)
		preview_layer.set_cell(tile_pos, source_id, tile_atlas_coords)
		last_preview_tile = tile_pos

	var world_generator = $"../WorldGenerator"

	#place or break tiles in generated chunks.
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		world_generator.place_tile_at_world_position(
			mouse_pos,
			tile_atlas_coords
		)

	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		world_generator.break_tile_at_world_position(mouse_pos)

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
