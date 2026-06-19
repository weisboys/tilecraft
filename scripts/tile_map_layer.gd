extends TileMapLayer

@export var source_id: int = 0
@export var tile_atlas_coords: Vector2i = Vector2i(0,0)

var tiles = [Vector2i(0,0), Vector2i(1,0)]
var selected_tile = 0

func _unhandled_input(event: InputEvent) -> void:
	var mouse_pos: Vector2 = get_global_mouse_position()
	
	var tile_pos: Vector2i = local_to_map(to_local(mouse_pos))
	
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		set_cell(tile_pos, source_id, tile_atlas_coords)
		print("tile placed!")
	elif event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_RIGHT:
		set_cell(tile_pos, -1)
		print("tile deleted!")

func _unhandled_key_input(event):
	if event.pressed:
		match event.keycode:
			KEY_1:
				selected_tile = 0
			KEY_2:
				selected_tile = 1
			KEY_3:
				selected_tile = 2

		tile_atlas_coords = tiles[selected_tile]
