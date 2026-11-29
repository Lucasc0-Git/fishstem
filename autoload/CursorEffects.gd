extends CanvasLayer

@export var flashlight_energy: float = 1.0

@onready var cursor_flashlight: PointLight2D = %CursorFlashlight

@onready var cursor_pos: Node2D = %CursorPos


func _ready() -> void:
	cursor_flashlight.visible = false

func _process(_delta: float) -> void:
	cursor_pos.position = get_viewport().get_mouse_position()
	
	if GameManager.game_loaded:
		cursor_flashlight.visible = true
	else:
		cursor_flashlight.visible = false
