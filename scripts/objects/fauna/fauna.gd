extends Node2D
class_name Fauna

@export var behavior: Behaviors = Behaviors.FOLLOW_CURSOR

@onready var state_machine: Node = $StateMachine

var current_state: FaunaState = null
var states: Dictionary[String, FaunaState] = {}

enum Behaviors {
	FOLLOW_CURSOR,
	
}

func _ready() -> void:
	
	
	
	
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
