extends Node2D
class_name Main

@onready var map: Map = $Map
@onready var hud: HUD = $HUD
@onready var canvas_modulate: CanvasModulate = %CanvasModulate
@onready var player: Player = $Player
@onready var ocean_current_timer: Timer = %OceanCurrentChangeTimer

var current_ocean_current: Vector2 = Vector2.ZERO
@export var min_ocean_current_change_time: float = 20.0
@export var max_ocean_current_change_time: float = 250.0

func _ready() -> void:
	GameManager.main = self
	_apply_loaded_data()
	
	map.level_changed.connect(_on_level_changed)
	MinigameManager.minigame_started.connect(_on_minigame_started)
	MinigameManager.minigame_finished.connect(_on_minigame_finished)
	await get_tree().process_frame
	_on_level_changed(map.current_level)
	
	GameManager.game_loaded = true
	GameManager.game_just_loaded.emit()

func _apply_loaded_data() -> void:
	if GameManager._loaded_data:
		var data: SaveData = GameManager._loaded_data
		GameManager.dna = data.dna
		ShopManager.player_purchased = data.player_purchased
		ShopManager.player_inventory = data.player_inventory
		player.global_position = data.player_pos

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

func randomize_ocean_current() -> void:
	current_ocean_current = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)).normalized()

func _on_ocean_current_change_timer_timeout() -> void:
	randomize_ocean_current()
	ocean_current_timer.start(randf_range(min_ocean_current_change_time, max_ocean_current_change_time))
