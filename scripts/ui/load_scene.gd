extends Control


func _ready() -> void:
	pass

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file(Constants.START_SCENE_FILEPATH)

func _on_load_scene_component_load_requested(save: String) -> void:
	GameManager.start_game(save)
