extends CharacterBody2D

const IDLE_COLUMN := 4
const WALK_FPS := 9.0
const ARRIVE_DISTANCE := 3.0
const STUCK_TIME := 0.35

signal walk_ended(reason: String)

@export var move_speed: float = 74.0
var nearby_interactable: WorldInteractable
var facing_row := 0
var anim_time := 0.0
var walking := false
var walk_target := Vector2.ZERO
var _stuck := 0.0
@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if walking and input_vector.length() > 0.1:
		walking = false
		walk_ended.emit("cancelled")
	if walking:
		var to_target := walk_target - global_position
		if to_target.length() <= ARRIVE_DISTANCE:
			walking = false
			walk_ended.emit("arrived")
		else:
			input_vector = to_target.normalized()
	velocity = input_vector * move_speed
	var before := global_position
	move_and_slide()
	if walking:
		if global_position.distance_to(before) < move_speed * delta * 0.25:
			_stuck += delta
		else:
			_stuck = 0.0
		if _stuck >= STUCK_TIME:
			walking = false
			walk_ended.emit("blocked")
	_update_animation(input_vector, delta)
	_update_nearest_interactable()

func walk_to(target: Vector2) -> void:
	walk_target = target
	walking = true
	_stuck = 0.0

func cancel_walk() -> void:
	walking = false
	_stuck = 0.0

func _update_animation(input_vector: Vector2, delta: float) -> void:
	var column := IDLE_COLUMN
	if input_vector.length() > 0.1:
		if absf(input_vector.x) > absf(input_vector.y):
			facing_row = 2 if input_vector.x > 0.0 else 1
		else:
			facing_row = 0 if input_vector.y > 0.0 else 3
		anim_time += delta * WALK_FPS
		column = int(anim_time) % 4
	else:
		anim_time = 0.0
	sprite.frame_coords = Vector2i(column, facing_row)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if is_instance_valid(nearby_interactable):
			get_parent().interact_with(nearby_interactable)

func _update_nearest_interactable() -> void:
	nearby_interactable = null
	var best_distance := INF
	for node in get_tree().get_nodes_in_group("world_interactables"):
		if node is WorldInteractable:
			var distance: float = global_position.distance_to(node.global_position)
			if distance <= node.interaction_radius and distance < best_distance:
				best_distance = distance
				nearby_interactable = node
