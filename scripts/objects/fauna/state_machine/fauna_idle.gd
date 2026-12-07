extends FaunaState
class_name FaunaStateIdle

func process_update(_delta: float) -> void:
	
	
	
	
	if fauna.behavior == fauna.Behaviors.FOLLOW_CURSOR:
		
		if fauna.global_position.distance_to(fauna.fc_target_pos) > fauna.fc_allowed_dist_from_target:
			fauna.change_state("FaunaFollowCursor")
