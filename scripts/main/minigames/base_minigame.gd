extends Node2D
class_name Minigame

@export var rewards: Dictionary = {"dna": 10}

signal completed(success: bool, rewards: Dictionary)

func launch(config: Dictionary = {}) -> void:
	_apply_global_config(config)
	_start_minigame(config)

func _start_minigame(_config: Dictionary = {}) -> void:
	pass

func _apply_global_config(config: Dictionary = {}) -> void:
	if config.has("flashlight"):
		CursorEffects.flashlight_active = config.get("flashlight", true)
	if config.has("light_level"):
		GameManager.main.set_light_level(config.get("light_level", Constants.LightLevels.BRIGHT))

func cleanup() -> void:
	if GameManager and GameManager.main:
		GameManager.main.set_light_level(GameManager.main.map.level_nodes[GameManager.main.map.current_level].light_level)
	_cleanup()
	queue_free()

func _cleanup() -> void: # Override this function instead of cleanup(), cleanup() is "global" to all minigames, _cleanup() is for that minigame
	pass

func _on_back_button_pressed() -> void:
	completed.emit(false, {})
