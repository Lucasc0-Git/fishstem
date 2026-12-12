extends PanelContainer
class_name InventoryItem

@onready var texture_rect: TextureRect = $HBoxContainer/TextureRect
@onready var label: Label = $HBoxContainer/Label

var icon: Texture2D = null
var count: int = 0:
	set(value):
		count = value
		_set_look()

func _ready() -> void:
	_set_look()

func _set_look() -> void:
	if not is_node_ready():
		return
	
	if icon and texture_rect:
		texture_rect.texture = icon
	if label:
		label.text = str(count)

func set_texture(texture: Texture2D) -> void:
	icon = texture
	_set_look()

func set_count(amount: int) -> void:
	count = amount

func add_count(amount: int) -> void:
	count += amount

func rm_amount(amount: int) -> void:
	count -= amount
