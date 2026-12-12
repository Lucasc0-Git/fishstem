extends Button
class_name HotbarSlot

@export var texture: Texture2D = null
@export var action: ActionsOnInteract
@export var needed_upgrades: Array[String] = []

@export_group("Start Minigame")
@export var minigame: PackedScene = null
@export var needed_items: Dictionary[String, int] = {}

enum ActionsOnInteract {
	START_MINIGAME,
	FLASHLIGHT,
	
}

signal interacted(action: ActionsOnInteract, args: Dictionary)


func _ready() -> void:
	icon = texture

func _on_pressed() -> void:
	match action:
		ActionsOnInteract.START_MINIGAME:
			interacted.emit(ActionsOnInteract.START_MINIGAME, {"minigame": minigame, "needed_items": needed_items})
		ActionsOnInteract.FLASHLIGHT:
			interacted.emit(ActionsOnInteract.FLASHLIGHT, {})
