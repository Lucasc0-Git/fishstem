extends Node2D
class_name Fauna

@export var behavior: Behaviors = Behaviors.FOLLOW_CURSOR
@export var action_after_lvl_change: ActionsAfterLvlChange = ActionsAfterLvlChange.FREE
@export var move_speed: float = 200.0
@export var accel: float = 700.0

@export_group("Follow cursor", "fc_")
@export var fc_radius: float = 30.0
@export var fc_move_speed_multiplier: float = 1.0
@export var fc_far_move_speed_mult: float = 2.0
@export var fc_far_accel_mult: float = 2.0
@export var fc_allowed_dist_from_target: float = 10.0
@export var fc_boost_activation_dist: float = 700.0
@export var fc_move_speed_randomizer: float = 50.0

@onready var state_machine: Node = $StateMachine
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var sprite: Sprite2D = $Sprite2D


var current_state: FaunaState = null
var states: Dictionary[String, FaunaState] = {}
var velocity: Vector2 = Vector2.ZERO
var target_velocity: Vector2 = Vector2.ZERO
var current_move_speed: float = 0.0
var current_accel: float = 0.0
var active_in_lvl: Map.Levels ##Used only when action_after_lvl_change is set to HIDE or HIDE_AND_RESET_POS

var fc_move_speed_offset: float = 0.0
var fc_target_pos: Vector2

enum Behaviors {
	FOLLOW_CURSOR,
	
}

enum ActionsAfterLvlChange {
	FREE,
	HIDE,
	HIDE_AND_RESET_POS,
	NOTHING,
	
}

func _ready() -> void:
	
	
	current_move_speed = move_speed
	current_accel = accel
	if behavior == Behaviors.FOLLOW_CURSOR:
		fc_move_speed_offset = randf_range(-fc_move_speed_randomizer, fc_move_speed_randomizer)
	GameManager.main.map.level_changed.connect(_on_level_changed)
	active_in_lvl = GameManager.main.map.current_level
	
	## StateMachine
	for child in state_machine.get_children():
		if child is FaunaState:
			states[child.name] = child
			child.fauna = self
	change_state("FaunaIdle")

func change_state(state_name: String) -> void:
	if current_state:
		current_state.exit()
	current_state = states.get(state_name, null)
	if current_state:
		current_state.enter()
	else:
		push_error("Fauna state invalid! (StateMachine error)")

func _on_level_changed(level: Map.Levels) -> void:
	match action_after_lvl_change:
		ActionsAfterLvlChange.HIDE:
			if level == active_in_lvl:
				visible = true
				set_process(true)
				set_physics_process(true)
			else:
				visible = false
				
				set_process(false)
				set_physics_process(false)
		ActionsAfterLvlChange.HIDE_AND_RESET_POS:
			if level == active_in_lvl:
				visible = true
				set_process(true)
				set_physics_process(true)
				global_position = Vector2.ZERO
			else:
				visible = false
				set_process(false)
				set_physics_process(false)
		ActionsAfterLvlChange.FREE:
			queue_free()
		ActionsAfterLvlChange.NOTHING:
			pass
		_:
			pass

func _physics_process(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)
	
	velocity = velocity.move_toward(target_velocity, current_accel * delta)
	if target_velocity.x < 0:
		sprite.flip_h = true
	else:
		sprite.flip_h = false
	
	global_position += velocity * delta

func _process(delta: float) -> void:
	
	if current_state:
		current_state.process_update(delta)
