extends Minigame
class_name FishFeedingMinigame

@export var needed_item: String = ""
@export var needed_interactions: int = 10
@export var interaction_cooldown: float = 0.5

@onready var interaction_cooldown_timer: Timer = $InteractionCooldownTimer

var progress: float = 0.0
var interactions: int = 0
var _can_interact: bool = true

func _start_minigame(_config: Dictionary = {}) -> void:
	CursorEffects.fish_food_bowl_active = true
	

func _input(event: InputEvent) -> void:
	
	if event.is_action_pressed("interact"):
		if _can_interact:
			CursorEffects.activate(CursorEffects.Tools.FISH_FOOD_BOWL)
			_can_interact = false
			interaction_cooldown_timer.start(interaction_cooldown)
			_on_interacted()

func _spawn_fish_food(pos: Vector2, radius: float, crumbles: int = 5) -> void:
	for i in range(crumbles):
		var angle: float = randf() * TAU
		var dist: float = randf() * radius
		var random_offset: Vector2 = Vector2.from_angle(angle) * dist
		var final_pos: Vector2 = pos + random_offset
		
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = ShopManager.item_textures.get("fish_food")
		sprite.global_position = final_pos
		sprite.scale = Vector2(0.1, 0.1)
		add_child(sprite)

func _on_interacted() -> void:
	interactions += 1
	progress = float(interactions) / float(needed_interactions)
	_spawn_fish_food(get_global_mouse_position(), 100)
	
	if interactions >= needed_interactions:
		if ShopManager.get_inventory_item_count(needed_item) > 0:
			ShopManager.consume_inventory_item(needed_item, 1)
		completed.emit(true, rewards)

func _on_interaction_cooldown_timer_timeout() -> void:
	_can_interact = true

func _cleanup() -> void:
	CursorEffects.fish_food_bowl_active = false
