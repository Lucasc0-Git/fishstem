extends FaunaState
class_name FaunaStateFollowCursor

@onready var target_pos_timer: Timer = $UpdateTargetPosTimer



func physics_update(_delta: float) -> void:
	var pos: Vector2 = fauna.global_position
	var next_path_pos: Vector2 = fauna.navigation_agent.get_next_path_position()
	var dir: Vector2 = pos.direction_to(next_path_pos)
	var dist_sq: float = pos.distance_squared_to(fauna.fc_target_pos)
	
	if dist_sq > fauna.fc_boost_activation_dist * fauna.fc_boost_activation_dist:
		fauna.current_move_speed = fauna.move_speed * fauna.fc_far_move_speed_mult
		fauna.current_accel = fauna.accel * fauna.fc_far_accel_mult
	else:
		fauna.current_move_speed = fauna.move_speed * fauna.fc_move_speed_multiplier
		fauna.current_accel = fauna.accel
	
	var velocity: Vector2 = dir * (fauna.current_move_speed + fauna.fc_move_speed_offset)
	
	fauna.target_velocity = velocity

func process_update(_delta: float) -> void:
	
	if fauna.global_position.distance_squared_to(fauna.fc_target_pos) <= fauna.fc_allowed_dist_from_target * fauna.fc_allowed_dist_from_target:
		fauna.change_state("FaunaIdle")


func _on_update_target_pos_timer_timeout() -> void:
	var radius: float = fauna.fc_radius
	var angle: float = randf() * TAU
	var dist: float = randf() * radius
	var random_offset: Vector2 = Vector2.from_angle(angle) * dist
	fauna.fc_target_pos = fauna.get_global_mouse_position() + random_offset
	
	fauna.navigation_agent.target_position = fauna.fc_target_pos
