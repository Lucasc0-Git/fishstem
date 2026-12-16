extends Resource
class_name SaveData

@export var dna: int = 0
@export var player_purchased: Dictionary[String, bool] = {}
@export var player_inventory: Dictionary[String, int] = {}
@export var player_pos: Vector2 = Vector2.ZERO
