extends Node


var main: Main = null
var game_loaded: bool = false
var minigame_active: bool = false

var dna: int = 0
var _loaded_data: SaveData = null

signal dna_changed()
signal game_just_loaded()

func _ready() -> void:
	get_viewport().use_hdr_2d = true
	get_window().hdr_output_requested = true

func add_dna(amount: int) -> void:
	if amount < 0: return
	dna += amount
	dna_changed.emit()

func remove_dna(amount: int) -> void:
	if amount < 0: return
	dna -= amount
	dna_changed.emit()

func set_dna(amount: int) -> void:
	if amount < 0: return
	dna = amount
	dna_changed.emit()

func start_game(save_name: String = "") -> void:
	print("starting the game")
	if save_name != "":
		print("Loading save: ", save_name)
	await SceneTransition.transition_callback(
		func(_args: Variant = []) -> void: 
			get_tree().change_scene_to_file(Constants.MAIN_SCENE_FILEPATH) 
			SaveManager.load_game(save_name)
	)
	
	get_tree().paused = false

## Helper functions

func get_all_children(node: Node) -> Array[Node]:
	var nodes: Array[Node] = []
	for child in node.get_children():
		nodes.append(child)
		nodes.append_array(get_all_children(child))
	return nodes
