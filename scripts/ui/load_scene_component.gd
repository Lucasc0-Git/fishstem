extends Control
class_name LoadSceneComponent

@onready var line_edit: LineEdit = %LineEdit
@onready var save_container: VBoxContainer = %SaveContainer
@onready var save_button_container: MarginContainer = %SaveButtonContainer

@export var action: Actions = Actions.SAVE

@export var save_placeholder_text: String = ""
@export var load_placeholder_text: String = ""

enum Actions {
	SAVE,
	LOAD
}

signal load_requested(save: String)
signal save_requested(save: String)

func _ready() -> void:
	match action:
		Actions.SAVE:
			line_edit.placeholder_text = save_placeholder_text
			save_button_container.visible = true
		Actions.LOAD:
			line_edit.placeholder_text = load_placeholder_text
			save_button_container.visible = false
	
	print("Saves found: ", SaveManager.get_all_saves())
	
	line_edit.text = ""
	_reset_save_list()

func _reset_save_list() -> void:
	for child in save_container.get_children():
		if child is SaveUIButton:
			child.queue_free()
	await get_tree().process_frame
	
	for save: String in SaveManager.get_all_saves():
		var save_node: SaveUIButton = preload(Constants.SAVE_UI_BUTTON_FILEPATH).instantiate()
		save_container.add_child(save_node)
		save_node.text = save
		save_node.name = save
		save_node.save_button_pressed.connect(_on_save_node_pressed)
		save_node.edit_pressed.connect(_on_save_edit_requested)
		save_node.delete_pressed.connect(_on_save_delete_requested)
	
	var children: Array = save_container.get_children()
	children.sort_custom(func(a: Node, b: Node) -> bool: return a.name.naturalnocasecmp_to(b.name) < 0)
	for i in range(children.size()):
		save_container.move_child(children[i], i)

func _on_save_edit_requested(_save_node: SaveUIButton) -> void:
	pass

func _on_save_delete_requested(save: String) -> void:
	if save != "":
		SaveManager.delete_save(save)
		_reset_save_list()

func _on_save_node_pressed(save: String) -> void:
	match action:
		Actions.SAVE:
			save_requested.emit(save)
			line_edit.text = ""
		Actions.LOAD:
			load_requested.emit(save)

func _toggle_searched_saves(new_text: String) -> void:
	var query: String = new_text.strip_edges()
	
	for save in save_container.get_children():
		save.visible = query.is_empty() or save.name.containsn(query)

func _on_line_edit_text_changed(new_text: String) -> void:
	_toggle_searched_saves(new_text)

#func _on_save_list_update_timer_timeout() -> void:
#	if is_visible_in_tree():
#		_reset_save_list()

func _on_save_button_pressed() -> void:
	if action != Actions.SAVE: return
	var text: String = line_edit.text
	if text == "": return
	text = text.validate_filename()
	save_requested.emit(text)
	line_edit.text = ""
