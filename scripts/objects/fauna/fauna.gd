extends CharacterBody2D
class_name Fauna

@export var behavior: Behaviors = Behaviors.FOLLOW_CURSOR
@export var action_after_lvl_change: ActionsAfterLvlChange = ActionsAfterLvlChange.FREE
@export var min_move_speed: float = 200.0
@export var max_move_speed: float = 200.0
@export var accel: float = 700.0
@export var life_span: float = -1.0 ## If negative, the fauna cant die from age.
@export_group("Life Stages")
@export var uses_life_stages: bool = true
@export var growth_time_min: float = 60.0
@export var growth_time_max: float = 180.0
@export var baby_texture: Texture2D = null ## If null, uses the normal texture.
@export var grown_texture: Texture2D = null ## Shouldnt be null, ts is the "normal texture".
@export_custom(PROPERTY_HINT_LINK, "") var baby_scale: Vector2 = Vector2(1.0, 1.0)
@export_custom(PROPERTY_HINT_LINK, "") var grown_scale: Vector2 = Vector2(1.0, 1.0)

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
@onready var growth_timer: Timer = $GrowthTimer
@onready var life_span_timer: Timer = $LifeSpanTimer

var move_speed: float = 0.0
var current_state: FaunaState = null
var states: Dictionary[String, FaunaState] = {}
var target_velocity: Vector2 = Vector2.ZERO
var current_move_speed: float = 0.0
var current_accel: float = 0.0
var active_in_lvl: Map.Levels ##Used only when action_after_lvl_change is set to HIDE or HIDE_AND_RESET_POS
var is_baby: bool = false:
	set(value):
		is_baby = value
		if value:
			scale = baby_scale
			if baby_texture:
				sprite.texture = baby_texture
			else:
				sprite.texture = grown_texture
		else:
			scale = grown_scale
			sprite.texture = grown_texture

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
	
	move_speed = randf_range(min_move_speed, max_move_speed)
	current_move_speed = move_speed
	current_accel = accel
	GameManager.main.map.level_changed.connect(_on_level_changed)
	active_in_lvl = GameManager.main.map.current_level
	
	if uses_life_stages:
		growth_timer.start(randf_range(growth_time_min, growth_time_max))
		is_baby = true
	else:
		is_baby = false
	
	if life_span >= 0:
		life_span_timer.start(life_span)
	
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
	
	move_and_slide()

func _process(delta: float) -> void:
	
	if current_state:
		current_state.process_update(delta)

func _on_growth_timer_timeout() -> void:
	if uses_life_stages:
		if is_baby:
			is_baby = false
			pass

func _on_life_span_timer_timeout() -> void:
	queue_free()
