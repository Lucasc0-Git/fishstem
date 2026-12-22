extends Control


@onready var quit_button: Button = %QuitButton
@onready var load_scene_component: LoadSceneComponent = %LoadSceneComponent
@onready var save_scene_component: LoadSceneComponent = %SaveSceneComponent
@onready var menu_container: VBoxContainer = %MenuContainer
@onready var back_button: Button = %BackButton


func _ready() -> void:
	visible = false
	back_button.visible = false
	load_scene_component.visible = false
	save_scene_component.visible = false
	load_scene_component.load_requested.connect(_on_load_requested)
	save_scene_component.save_requested.connect(_on_save_requested)
	
	if OS.get_name() == "Web":
		quit_button.visible = false

func _unhandled_input(event: InputEvent) -> void:
	
	if event.is_action_pressed("pause"):
		pause_game()

func pause_game() -> void:
	get_tree().paused = true
	menu_container.visible = true
	show()

func unpause_game() -> void:
	hide()
	get_tree().paused = false

func _on_resume_button_pressed() -> void:
	unpause_game()

func _on_save_button_pressed() -> void:
	menu_container.hide()
	back_button.show()
	save_scene_component.show()
	save_scene_component._reset_save_list()

func _on_load_button_pressed() -> void:
	menu_container.hide()
	back_button.show()
	load_scene_component.show()
	load_scene_component._reset_save_list()

func _on_menu_button_pressed() -> void:
	GameManager.game_loaded = false
	CursorEffects.flashlight_active = false
	SceneTransition.change_scene_to_file(Constants.START_SCENE_FILEPATH)

func _on_quit_button_pressed() -> void:
	get_tree().quit()


func _on_load_requested(save_name: String) -> void:
	get_tree().paused = true
	GameManager.game_loaded = false
	GameManager.start_game(save_name)

func _on_save_requested(save_name: String) -> void:
	SaveManager.save_game(save_name)
	save_scene_component._reset_save_list()
	_on_back_button_pressed()

func _on_back_button_pressed() -> void:
	back_button.hide()
	load_scene_component.hide()
	save_scene_component.hide()
	menu_container.show()
	load_scene_component.line_edit.text = ""
