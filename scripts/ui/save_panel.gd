extends Button
class_name SaveUIButton


signal save_button_pressed(save: String)

func _on_pressed() -> void:
	save_button_pressed.emit(name)
