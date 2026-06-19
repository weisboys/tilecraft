extends Camera2D

@export var speed: float = 250.0

func _process(delta: float) -> void:
	var input_direction := Vector2.ZERO
	
	input_direction.x = Input.get_action_strength("move_camera_right") - Input.get_action_strength("move_camera_left")
	input_direction.y = Input.get_action_strength("move_camera_down") - Input.get_action_strength("move_camera_up")
	
	#prevent faster diagonal movement
	input_direction = input_direction.normalized()
	
	position += input_direction * speed * delta
