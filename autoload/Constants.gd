extends RefCounted
class_name Constants

const MAIN_SCENE_FILEPATH: String = "res://scenes/main/main.tscn"
const START_SCENE_FILEPATH: String = "res://scenes/ui/start_scene.tscn"
const SAVE_UI_BUTTON_FILEPATH: String = "res://scenes/ui/save_panel.tscn"
const LOAD_SCENE_FILEPATH: String = "res://scenes/ui/load_scene.tscn"

enum LightLevels {
	BRIGHT,
	DARKER,
	DARK,
	VERY_DARK,
	BLACK,
	PITCH_BLACK
}

const light_levels: Dictionary = {
	LightLevels.BRIGHT: Color(0.733, 0.733, 0.733, 1.0),
	LightLevels.DARKER: Color(0.622, 0.622, 0.622, 1.0),
	LightLevels.DARK: Color(0.49, 0.49, 0.49, 1.0),
	LightLevels.VERY_DARK: Color(0.3, 0.3, 0.3, 1.0),
	LightLevels.BLACK: Color(0.144, 0.144, 0.144, 1.0),
	LightLevels.PITCH_BLACK: Color(0.02, 0.02, 0.02, 1.0)
}

static func get_light_color(light_level: LightLevels) -> Color:
	return light_levels[light_level]
