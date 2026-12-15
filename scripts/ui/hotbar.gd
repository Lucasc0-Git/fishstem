extends Control
class_name Hotbar

@onready var container: HBoxContainer = $PanelContainer/HBoxContainer

func _ready() -> void:
	_connect_signals()
	_toggle_slots()
	_check_slots_for_needed_items()
	ShopManager.shop_item_purchased.connect(_on_shop_item_purchased)
	ShopManager.player_inventory_changed.connect(_on_inventory_changed)

func _connect_signals() -> void:
	for node: HotbarSlot in container.get_children():
		if not node.interacted.is_connected(_on_hotbar_slot_interacted):
			node.interacted.connect(_on_hotbar_slot_interacted)

func _toggle_slots() -> void:
	for node: HotbarSlot in container.get_children():
		var needed_upgrades: Array[String] = node.needed_upgrades
		var has_upgrades: bool = true
		for upgrade in needed_upgrades:
			if not ShopManager.has_upgrade(upgrade):
				has_upgrades = false
		if has_upgrades:
			node.visible = true
		else:
			node.visible = false

func _check_slots_for_needed_items() -> void:
	for node: HotbarSlot in container.get_children():
		var has_enough: bool = _has_enough_needed_items(node.needed_items)
		node.disabled = !has_enough

func _has_enough_needed_items(needed_items: Dictionary) -> bool:
	var has_items: bool = true
	for item in needed_items:
		var current_item_count: int = ShopManager.get_inventory_item_count(item)
		var needed_item_count: int = needed_items.get(item, 0)
		if needed_item_count > current_item_count:
			has_items = false
	
	if not has_items:
		return false
	return true

func _remove_needed_items_from_inventory(needed_items: Dictionary) -> void:
	for item in needed_items:
		ShopManager.consume_inventory_item(item, needed_items.get(item, 0))

func _on_hotbar_slot_interacted(action: HotbarSlot.ActionsOnInteract, args: Dictionary) -> void:
	match action:
		HotbarSlot.ActionsOnInteract.START_MINIGAME:
			var uses_needed_items: bool = false
			if args.has("needed_items"):
				uses_needed_items = true
				if not _has_enough_needed_items(args.get("needed_items", {})):
					return
			if args.has("minigame"):
				MinigameManager.launch(args.get("minigame"))
				if uses_needed_items:
					var finished_values: Array = await MinigameManager.minigame_finished
					var success: bool = finished_values[0]
					if success:
						_remove_needed_items_from_inventory(args.get("needed_items", {}))
		_:
			pass

func _on_inventory_changed() -> void:
	_check_slots_for_needed_items()

func _on_shop_item_purchased(_id: String) -> void:
	_toggle_slots()
