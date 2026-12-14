extends CanvasLayer

@export var flashlight_energy: float = 1.0
@export var fish_food_bowl_use_rotation: float = 0.0 ## In degrees.
@export var hammer_use_rotation: float = 0.0 ## In degrees.
@export_custom(PROPERTY_HINT_LINK, "") var scrubber_use_scale: Vector2 = Vector2(1.0, 1.0)
@export_custom(PROPERTY_HINT_LINK, "") var scrubber_normal_scale: Vector2 = Vector2(1.0, 1.0)

@onready var cursor_flashlight: PointLight2D = %CursorFlashlight
@onready var cursor_pos: Node2D = %CursorPos
@onready var fish_food_bowl: Sprite2D = %FishFoodBowl
@onready var hammer: Sprite2D = %Hammer
@onready var scrubber: Sprite2D = %Scrubber

enum Tools {
	FISH_FOOD_BOWL,
	HAMMER,
	SCRUBBER,
	
}

var hammer_active: bool = false:
	set(value):
		hammer_active = value
		if hammer:
			hammer.visible = value

var fish_food_bowl_active: bool = false:
	set(value):
		fish_food_bowl_active = value
		if fish_food_bowl:
			fish_food_bowl.visible = value

var flashlight_active: bool = false:
	set(value):
		flashlight_active = value
		if cursor_flashlight:
			cursor_flashlight.visible = value

var scrubber_active: bool = false:
	set(value):
		scrubber_active = value
		if scrubber:
			scrubber.visible = value

func _ready() -> void:
	flashlight_active = false
	fish_food_bowl_active = false
	hammer_active = false
	scrubber_active = false
	
	GameManager.game_just_loaded.connect(_on_game_loaded)

func activate(tool: Tools) -> void:
	match tool:
		Tools.FISH_FOOD_BOWL:
			if fish_food_bowl_active:
				fish_food_bowl.rotation_degrees = fish_food_bowl_use_rotation
				await get_tree().create_timer(0.25).timeout
				fish_food_bowl.rotation_degrees = 0.0
		Tools.HAMMER:
			if hammer_active:
				hammer.rotation_degrees = hammer_use_rotation
				await get_tree().create_timer(0.2).timeout
				hammer.rotation_degrees = 0.0
		Tools.SCRUBBER:
			if scrubber_active:
				scrubber.scale = scrubber_use_scale
		_:
			pass

func unactivate(tool: Tools) -> void:
	match tool:
		Tools.FISH_FOOD_BOWL:
			fish_food_bowl.rotation_degrees = 0.0
		Tools.HAMMER:
			hammer.rotation_degrees = 0.0
		Tools.SCRUBBER:
			scrubber.scale = scrubber_normal_scale
		_:
			pass

func _process(_delta: float) -> void:
	cursor_pos.position = get_viewport().get_mouse_position()

func _on_game_loaded() -> void:
	flashlight_active = true
