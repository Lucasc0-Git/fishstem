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

func _on_interacted() -> void:
	interactions += 1
	if interactions >= needed_interactions:
		if ShopManager.get_inventory_item_count(needed_item) > 0:
			ShopManager.consume_inventory_item(needed_item, 1)
		completed.emit(true, rewards)

func _on_interaction_cooldown_timer_timeout() -> void:
	_can_interact = true

func _cleanup() -> void:
	CursorEffects.fish_food_bowl_active = false
