extends CanvasLayer
class_name HUD


@onready var dna_label: Label = %DNALabel
@onready var shop: Shop = $Shop
@onready var inventory_box: VBoxContainer = $InGameHUD/InventoryBox
@onready var hotbar: Hotbar = $InGameHUD/Hotbar

@onready var debug_overlay: Control = $DEBUGOverlay

var shop_visible: bool = false

func _ready() -> void:
	while not GameManager.game_loaded:
		await get_tree().process_frame
	
	shop.visible = false
	_update_inventory_box()
	
	if dna_label:
		dna_label.text = "DNA: %s" % [GameManager.dna]
	
	MinigameManager.minigame_started.connect(_on_minigame_started)
	MinigameManager.minigame_finished.connect(_on_minigame_finished)
	ShopManager.player_inventory_changed.connect(_on_player_inventory_changed)
	GameManager.dna_changed.connect(_on_dna_changed)

func _on_minigame_started() -> void:
	hotbar.hide()

func _on_minigame_finished(_success: bool, _rewards: Dictionary) -> void:
	hotbar.show()

func _on_player_inventory_changed() -> void:
	_update_inventory_box()

func _update_inventory_box() -> void:
	var items: Dictionary[String, int] = ShopManager.player_inventory
	for node: InventoryItem in inventory_box.get_children():
		node.queue_free()
	for item: String in items:
		if items[item] <= 0:
			continue
		var inventory_item: InventoryItem = preload("res://scenes/ui/inventory_item.tscn").instantiate()
		inventory_box.add_child(inventory_item)
		inventory_item.set_texture(ShopManager.get_item_texture(item))
		inventory_item.set_count(items[item])

func _on_dna_changed() -> void:
	if not dna_label: return
	dna_label.text = "DNA: %s" % [GameManager.dna]

func _on_shop_button_toggled(toggled_on: bool) -> void:
	shop.visible = toggled_on
	shop_visible = toggled_on

func _input(event: InputEvent) -> void:
	
	if event.is_action_pressed("DEBUG_toggle_debug_overlay"):
		debug_overlay.visible = !debug_overlay.visible
