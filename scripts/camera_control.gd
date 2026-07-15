extends Camera2D

@export var speed: float = 250.0
@export var zoom_speed: Vector2 = Vector2(0.2,0.2)
@export var min_zoom: Vector2 = Vector2(0.5,0.5)
@export var max_zoom: Vector2 = Vector2(8.0,8.0)

var target_zoom: Vector2 = Vector2(1.0,1.0)

func _ready() -> void:
	target_zoom = zoom

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_camera_in"):
		target_zoom += zoom_speed
	elif event.is_action_pressed("zoom_camera_out"):
		target_zoom -= zoom_speed
	
	target_zoom = target_zoom.clamp(min_zoom, max_zoom)

func _process(delta: float) -> void:
	#handle moving camera
	var input_direction := Vector2.ZERO
	
	input_direction.x = Input.get_action_strength("move_camera_right") - Input.get_action_strength("move_camera_left")
	input_direction.y = Input.get_action_strength("move_camera_down") - Input.get_action_strength("move_camera_up")
	
	#prevent faster diagonal movement
	input_direction = input_direction.normalized()
	
	position += input_direction * speed * delta
	
	zoom = zoom.lerp(target_zoom, 0.1)
	
