extends Node2D
class_name Main

@onready var map: Map = $Map
@onready var hud: HUD = $HUD
@onready var canvas_modulate: CanvasModulate = %CanvasModulate
@onready var player: Player = $Player


func _ready() -> void:
	GameManager.main = self
	
	map.level_changed.connect(_on_level_changed)
	MinigameManager.minigame_started.connect(_on_minigame_started)
	MinigameManager.minigame_finished.connect(_on_minigame_finished)
	await get_tree().process_frame
	_on_level_changed(map.current_level)
	
	GameManager.game_loaded = true
	GameManager.game_just_loaded.emit()

func _input(event: InputEvent) -> void:
	
	
	
	
	if event.is_action_pressed("DEBUG_add_dna"):
		GameManager.add_dna(50)

func _on_level_changed(to: Map.Levels) -> void:
	set_light_level(map.level_nodes[to].light_level)

func set_light_level(light_level: Constants.LightLevels) -> void:
	canvas_modulate.color = Constants.get_light_color(light_level)

func _on_minigame_started() -> void:
	map.hide()
	#canvas_modulate.hide()

func _on_minigame_finished(_success: bool, rewards: Dictionary) -> void:
	map.show()
	#canvas_modulate.show()
	
	for reward in rewards:
		if reward == "dna":
			GameManager.add_dna(rewards[reward])
		if reward == "spawn_fauna":
			for i in range(10):
				map.spawn_fauna(map.fish, Vector2(randf_range(-150, 150), randf_range(-150, 150)))
