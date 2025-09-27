extends Node2D

const MAX_FORCE: float = 600
const MAX_SPEED: float = 300
const MAX_DISTANCE: float = 800

var acceleration: Vector2 = Vector2(0, 0)
var velocity: Vector2 = Vector2(0, 0)
@onready var window = get_parent().get_window()

func apply_force(force: Vector2):
	acceleration = force

func calc_steering(
	target: Vector2,
	inverse_direction: bool = false,
	max_distance: float = MAX_DISTANCE
) -> Vector2:
	var direction: Vector2
	if inverse_direction:
		direction = global_position - target
	else:
		direction = target - global_position
	if direction.length() > max_distance:
		return Vector2(0, 0)
	var desired_velocity = direction.normalized() * MAX_SPEED
	var m: float
	if inverse_direction:
		m = remap(direction.length(), 0, max_distance, 1, 0)
	else:
		m = remap(direction.length(), 0, max_distance, 0, 1)
	var steering = (desired_velocity - velocity) * m
	steering = steering.limit_length(MAX_FORCE)
	return steering

func seek(target: Vector2):
	apply_force(calc_steering(target))

func flee(target: Vector2):
	apply_force(calc_steering(target, true, 300))

func update(delta: float):
	velocity += acceleration * delta
	velocity = velocity.limit_length(MAX_SPEED)
	global_position += velocity * delta
	acceleration *= 0
	rotation = velocity.angle() - PI/2

func loop_position() -> void:
	if global_position.x > window.size.x:
		global_position.x = 0
	if global_position.y > window.size.y:
		global_position.y = 0
	if global_position.x < 0:
		global_position.x = window.size.x
	if global_position.y < 0:
		global_position.y = window.size.y

func limit_position() -> void:
	global_position.x = max(global_position.x, 0)
	global_position.x = min(global_position.x, window.size.x)
	global_position.y = max(global_position.y, 0)
	global_position.y = min(global_position.y, window.size.y)

func _process(delta: float) -> void:
	update(delta)
	loop_position()
	#limit_position()
