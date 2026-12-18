@tool
extends Node2D
class_name PointsContainer

@export var points: Array[Vector2] = []:
	set(value):
		points = value
		queue_redraw()

func _draw() -> void:
	if Engine.is_editor_hint():
		for point in points:
			draw_circle(point, 5.0, Color.LIGHT_BLUE)
