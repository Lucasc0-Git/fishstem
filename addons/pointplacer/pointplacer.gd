@tool
extends EditorPlugin


var active_node: PointsContainer = null

func _handles(object: Object) -> bool:
	return object is PointsContainer

func _edit(object: Object) -> void:
	if object is PointsContainer:
		active_node = object
	else:
		active_node = null

func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not is_instance_valid(active_node):
		return false
	
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if event.shift_pressed:
			var local_pos: Vector2 = active_node.get_local_mouse_position()
			
			var undo_redo := get_undo_redo()
			undo_redo.create_action("Add Vector2 point")
			undo_redo.add_do_method(self, "_add_point", active_node, local_pos)
			undo_redo.add_undo_method(self, "_remove_last_point", active_node)
			undo_redo.commit_action()
			
			return true
	
	return false

func _add_point(node: PointsContainer, pos: Vector2) -> void:
	var new_points: Array[Vector2] = node.points.duplicate()
	new_points.append(pos)
	node.points = new_points
	node.notify_property_list_changed()

func _remove_last_point(node: PointsContainer) -> void:
	var new_points: Array[Vector2] = node.points.duplicate()
	new_points.pop_back()
	node.points = new_points
	node.notify_property_list_changed()
