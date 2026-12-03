@tool
extends Node2D
class_name Map


@onready var flora_node: Node2D = $Flora
@onready var fauna_node: Node2D = $Fauna

@export var fish: PackedScene

signal level_changed(to: Levels)

enum Levels {
	TestingMap,
	Lvl1,
	Lvl2,
	Lvl3,
	
}

@onready var level_nodes: Dictionary = {
	Levels.TestingMap: $TestingMap,
	Levels.Lvl1: $Lvl1,
	Levels.Lvl2: $Lvl2,
	Levels.Lvl3: $Lvl3
}

@export var current_level: Levels = Levels.TestingMap:
	set(value):
		current_level = value
		if is_node_ready():
			_apply_lvl_visibility(value)
			level_changed.emit(value)

func _ready() -> void:
	_apply_lvl_visibility(current_level)

func change_level(to: Levels) -> void:
	current_level = to

func _apply_lvl_visibility(to: Levels) -> void:
	var level_node: Node = level_nodes.get(to, null)
	if not level_node: return
	
	for node in level_nodes.values():
		if node == level_node:
			node.visible = true
		else:
			node.visible = false



func spawn_ice(pos: Vector2, _scale: Vector2, _rotation_deg: float) -> void:
	var level_node: Node2D = level_nodes.get(current_level, null)
	if not level_node: return
	
	var ice: IceGameObject = IceGameObject.new()
	ice.global_position = pos
	ice.scale = _scale
	ice.rotation_degrees = _rotation_deg
	level_node.add_child(ice)

func spawn_dirt(pos: Vector2, _scale: Vector2, _rotation_deg: float) -> void:
	var lvl_node: Node2D = level_nodes.get(current_level, null)
	if not lvl_node: return
	
	var dirt: DirtGameObject = DirtGameObject.new()
	dirt.global_position = pos
	dirt.scale = _scale
	dirt.rotation_degrees = _rotation_deg
	lvl_node.add_child(dirt)

func rm_fauna() -> void:
	for child in fauna_node.get_children():
		if child is Fauna:
			child.queue_free()

func spawn_fauna(scene: PackedScene, pos: Vector2) -> void:
	var fauna: Fauna = scene.instantiate() as Fauna
	fauna.global_position = pos
	fauna_node.add_child(fauna)

func rm_flora() -> void:
	for child in flora_node.get_children():
		pass
