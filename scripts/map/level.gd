@tool
extends Node2D
class_name Level

@export var light_level: Constants.LightLevels = Constants.LightLevels.BRIGHT ## Not sure how will I apply ts, so for now its float
@export var lvl_boundaries: Rect2 = Rect2():
	set(value):
		lvl_boundaries = value
		
		queue_redraw()
@export var player_starting_pos: Vector2 = Vector2.ZERO
@export var player_starting_zoom: Vector2 = Vector2(1.0, 1.0)

@onready var terrain_polygon: Polygon2D = $Polygon2D

func _draw() -> void:
	if Engine.is_editor_hint():
		draw_rect(lvl_boundaries, Color.WHITE, false, 10.0, false)
