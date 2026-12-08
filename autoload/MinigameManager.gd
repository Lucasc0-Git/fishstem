extends Node

signal minigame_started
signal minigame_finished(success: bool, rewards: Dictionary)

var active_minigame: Minigame = null

func launch(scene: PackedScene, config: Dictionary = {}) -> void:
	if active_minigame != null or scene == null: return
	
	GameManager.minigame_active = true
	active_minigame = scene.instantiate() as Minigame
	get_tree().root.add_child(active_minigame)
	get_tree().paused = true
	
	active_minigame.completed.connect(_on_minigame_completed)
	active_minigame.launch(config)
	minigame_started.emit()

func _on_minigame_completed(success: bool, rewards: Dictionary) -> void:
	minigame_finished.emit(success, rewards)
	get_tree().paused = false
	CursorEffects.flashlight_active = true
	active_minigame.cleanup()
	GameManager.minigame_active = false
	active_minigame = null
