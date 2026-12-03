extends CanvasLayer

@export var flashlight_energy: float = 1.0

@onready var cursor_flashlight: PointLight2D = %CursorFlashlight

@onready var cursor_pos: Node2D = %CursorPos

var flashlight_active: bool = false:
	set(value):
		flashlight_active = value
		if cursor_flashlight:
			cursor_flashlight.visible = value

func _ready() -> void:
	flashlight_active = false
	GameManager.game_just_loaded.connect(_on_game_loaded)

func _process(_delta: float) -> void:
	cursor_pos.position = get_viewport().get_mouse_position()

func _on_game_loaded() -> void:
	flashlight_active = true
