extends Node


var available_purchases: Dictionary[String, bool] = {}
var player_purchased: Dictionary[String, bool] = {}
var player_inventory: Dictionary[String, int] = {}

var item_textures: Dictionary[String, Texture2D] = {
	"fish_food_bowl": preload("res://textures/fish_food_bowl.png"),
	"fish_food": preload("res://textures/fish_food.png"),
	
}

signal shop_item_purchased(id: String)
signal player_inventory_changed()

func get_item_texture(id: String) -> Texture2D:
	if item_textures.has(id):
		return item_textures[id]
	else:
		return null

func register_shop_item(id: String) -> void:
	if not available_purchases.has(id):
		available_purchases[id] = true

func add_inventory_item(id: String, amount: int) -> void:
	if not player_inventory.has(id):
		player_inventory[id] = 0
	player_inventory[id] += amount
	player_inventory_changed.emit()

func consume_inventory_item(id: String, amount: int) -> void:
	if not player_inventory.has(id):
		return
	player_inventory[id] -= amount
	if player_inventory[id] <= 0:
		player_inventory.erase(id)
	player_inventory_changed.emit()

func get_inventory_item_count(id: String) -> int:
	return player_inventory.get(id, 0)

func buy_shop_item(id: String) -> void:
	if available_purchases.has(id) and not player_purchased.has(id):
		player_purchased[id] = true
		shop_item_purchased.emit(id)

func has_upgrade(id: String) -> bool:
	return player_purchased.has(id)

"""
Available upgrades:
	- Flora:
		Kelp
		
	- Fauna:
		Fsh
		
	- Upgrades:
		
"""
