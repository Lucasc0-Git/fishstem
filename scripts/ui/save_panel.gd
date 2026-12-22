extends PanelContainer
class_name SaveUIButton

@onready var action_button: Button = %ActionButton
@onready var text: String = "":
	set(value):
		action_button.text = value
	get():
		return action_button.text

signal save_button_pressed(save: String)
signal edit_pressed(node: SaveUIButton)
signal delete_pressed(save: String)

func _on_action_button_pressed() -> void:
	save_button_pressed.emit(name)

func _on_edit_button_pressed() -> void:
	edit_pressed.emit(self)

func _on_delete_button_pressed() -> void:
	delete_pressed.emit(name)
