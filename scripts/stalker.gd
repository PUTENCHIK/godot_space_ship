extends Node2D

const MAX_FORCE: float = 800
const MAX_SPEED: float = 450
const MAX_DISTANCE: float = 250
const FEELER_LENGTH: float = 10

var acceleration: Vector2 = Vector2(0, 0)
var velocity: Vector2 = Vector2(0, 0)
@onready var window = get_parent().get_window()
@onready var line = get_node("EnemyArea/Line2D")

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

func persue(target: Vector2, target_velocity: Vector2):
	var direction = target - global_position
	var speed: float = velocity.length()
	if speed == 0:
		speed = MAX_SPEED
	var ahead_time: float = direction.length() / speed
	var predict = target + target_velocity * ahead_time * 10
	seek(predict)

func evade(target: Vector2, target_velocity: Vector2):
	var direction = target - global_position
	var speed: float = velocity.length()
	if speed == 0:
		speed = MAX_SPEED
	var ahead_time: float = direction.length() / speed
	var predict = target + target_velocity * ahead_time * 10
	flee(predict)

func separation(others: Array[Node2D]):
	var steering: Vector2 = Vector2.ZERO
	var count: int = 0
	for other in others:
		if other.global_position == global_position:
			continue
		var direction: Vector2 = other.global_position - global_position
		var distance: float = direction.length()
		if distance >= 0 and distance < MAX_DISTANCE:
			var away: Vector2 = -direction.normalized()
			away *= 1 / distance
			steering += away
			count += 1
	if count > 0:
		steering /= count
		steering = steering.normalized() * MAX_SPEED
		steering -= velocity
		steering = steering.limit_length(MAX_FORCE)
		apply_force(steering)

func alignment(others: Array[Node2D]):
	var mean_velocity: Vector2 = Vector2.ZERO
	var count: int = 0
	for other in others:
		var other_velocity = other.velocity
		if other.global_position == global_position:
			continue
		var direction: Vector2 = other.global_position - global_position
		var distance: float = direction.length()
		if distance >= 0 and distance < MAX_DISTANCE:
			mean_velocity += other_velocity
			count += 1
	if count > 0:
		mean_velocity /= count
		mean_velocity = mean_velocity.normalized() * MAX_SPEED
		mean_velocity -= velocity
		var steering = mean_velocity - velocity
		apply_force(steering.limit_length(MAX_FORCE))

func cohesion(others: Array[Node2D]):
	var mean_position: Vector2 = Vector2.ZERO
	var count: int = 0
	for other in others:
		if other.global_position == global_position:
			continue
		var direction: Vector2 = other.global_position - global_position
		var distance: float = direction.length()
		if distance >= 0 and distance < MAX_DISTANCE:
			mean_position += other.global_position
			count += 1
	if count > 0:
		mean_position /= count
		seek(mean_position)

func avoidance(others: Array[Node2D]):
	var forward: Vector2 = velocity.normalized()
	var center_feeler = global_position + forward * FEELER_LENGTH
	line.points[0] = global_position
	line.points[1] = center_feeler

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
