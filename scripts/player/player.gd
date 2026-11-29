extends Node2D
class_name Player

@export var move_speed: float = 700
@export var camera_pan_speed: float = 1.0

var is_dragging: bool = false:
	set(value):
		is_dragging = value
		if value:
			if camera:
				camera.position_smoothing_enabled = false
		else:
			if camera:
				camera.position_smoothing_enabled = true

@onready var camera: Camera2D = $Camera2D

var main: Main = null
var input_dir: Vector2 = Vector2.ZERO
var player_bounds: Rect2

func _ready() -> void:
	MinigameManager.minigame_finished.connect(_on_minigame_finished)
	
	while not GameManager.game_loaded:
		await get_tree().process_frame
	
	main = GameManager.main
	
	_set_camera_bounds()
	_set_player_bounds()
	if main and main.map:
		main.map.level_changed.connect(_on_level_changed)

func _process(_delta: float) -> void:
	input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")

func _physics_process(delta: float) -> void:
	if not GameManager.minigame_active and main:
		global_position += input_dir.normalized() * (move_speed / camera.zoom.x) * delta
		global_position = global_position.clamp(player_bounds.position, player_bounds.end)
	
	if not main:
		main = GameManager.main

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action("grab_map"):
		is_dragging = event.pressed
		get_viewport().set_input_as_handled()
	
	elif event is InputEventMouseMotion and is_dragging:
		global_position -= (event.relative * camera_pan_speed) / camera.zoom
		get_viewport().set_input_as_handled()

func _set_camera_bounds() -> void:
	if main and main.map:
		var map: Map = main.map
		var bounds: Rect2 = map.level_nodes[map.current_level].lvl_boundaries
		camera.limit_left = int(bounds.position.x)
		camera.limit_right = int(bounds.end.x)
		camera.limit_top = int(bounds.position.y)
		camera.limit_bottom = int(bounds.end.y)

func _set_player_bounds() -> void:
	var map: Map = main.map
	var lvl_bounds: Rect2 = map.level_nodes[map.current_level].lvl_boundaries
	var screen_size := get_viewport_rect().size
	var camera_zoom: Vector2 = camera.zoom
	
	var rect: Rect2 = lvl_bounds
	rect.size = lvl_bounds.size - (2 * ((screen_size / 2) / camera_zoom))
	rect.position += (screen_size / 2) / camera_zoom
	player_bounds = rect

func _input(event: InputEvent) -> void:
	if not main: return
	
	# Zoom
	if main.hud.shop_visible: return
	if event.is_action_pressed("zoom"):
		camera.zoom += Vector2(0.2, 0.2)
		if camera.zoom >= Vector2(4, 4):
			camera.zoom = Vector2(4, 4)
		_set_player_bounds()
	elif event.is_action_pressed("unzoom"):
		camera.zoom -= Vector2(0.2, 0.2)
		if camera.zoom <= Vector2(1, 1):
			camera.zoom = Vector2(1, 1)
		_set_player_bounds()

func _on_level_changed(_to: Map.Levels) -> void:
	_set_camera_bounds()
	_set_player_bounds()

func _on_minigame_finished(_success: bool, _rewards: Dictionary) -> void:
	camera.make_current()
