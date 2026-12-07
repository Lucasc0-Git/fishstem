extends Node2D
class_name Fauna

@export var behavior: Behaviors = Behaviors.FOLLOW_CURSOR
@export var move_speed: float = 200.0
@export var accel: float = 700.0

@export_group("Follow cursor", "fc_")
@export var fc_radius: float = 30.0
@export var fc_move_speed_multiplier: float = 1.0
@export var fc_far_move_speed_mult: float = 2.0
@export var fc_far_accel_mult: float = 2.0
@export var fc_allowed_dist_from_target: float = 10.0
@export var fc_boost_activation_dist: float = 700.0

@onready var state_machine: Node = $StateMachine
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var sprite: Sprite2D = $Sprite2D


var current_state: FaunaState = null
var states: Dictionary[String, FaunaState] = {}
var velocity: Vector2 = Vector2.ZERO
var target_velocity: Vector2 = Vector2.ZERO
var current_move_speed: float = 0.0
var current_accel: float = 0.0

var fc_target_pos: Vector2

enum Behaviors {
	FOLLOW_CURSOR,
	
}

func _ready() -> void:
	
	
	current_move_speed = move_speed
	current_accel = accel
	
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
