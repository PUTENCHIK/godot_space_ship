extends Node2D

const SPEED_STEP: float = 5
const SPEED_MAX: float = 500
const SHIELD_RECOVERY_TIME: float = 3
const SIMPLE_ROTATION_SPEED_STEP: float = 0.1
const SPACE_ROTATION_SPEED_STEP: float = 0.001
const ROTATION_SPEED_MAX: float = 0.2

var speed: float = 0
var rotation_speed: float = 0
var direction: Vector2 = Vector2(0, 0)
var velocity: Vector2 = Vector2(0, 0)
var shield_timer: float = SHIELD_RECOVERY_TIME
@onready var window = get_parent().get_window()
@onready var shield_sprite: Sprite2D = get_node("ShipArea/ShipSprite/ShieldSprite")
@onready var flame_sprite: Sprite2D = get_node("ShipArea/ShipSprite/FlameSprite")
@onready var ship: Area2D = get_node("ShipArea")

func calc_direction() -> Vector2:
	var x = 0.1 * cos(ship.rotation - PI/2)
	var y = 0.1 * sin(ship.rotation - PI/2)
	return Vector2(x, y)

func _ready() -> void:
	direction = calc_direction()

func process_shield(delta: float) -> void:
	shield_timer += delta
	shield_timer = min(shield_timer, SHIELD_RECOVERY_TIME)
	if not shield_sprite.visible and shield_timer >= SHIELD_RECOVERY_TIME:
		shield_sprite.visible = true
	
	var label: Label = get_node("InfoLabel")
	var percent = int(shield_timer / SHIELD_RECOVERY_TIME * 100)
	label.text = "%d%%" % (percent)
	label.modulate = Color8(255, 0, 0) if percent < 100 else Color8(0, 255, 0)

func process_flame() -> void:
	if Input.is_action_just_pressed("ui_up"):
		flame_sprite.visible = true
	elif Input.is_action_just_released("ui_up"):
		flame_sprite.visible = false

func process_simple_movement(delta) -> void:
	if Input.is_action_pressed("ui_left"):
		ship.rotation -= SIMPLE_ROTATION_SPEED_STEP
	if Input.is_action_pressed("ui_right"):
		ship.rotation += SIMPLE_ROTATION_SPEED_STEP
	if Input.is_action_pressed("ui_down"):
		speed -= SPEED_STEP
		speed = max(speed, 0)
	if Input.is_action_pressed("ui_up"):
		speed += SPEED_STEP
		speed = min(speed, SPEED_MAX)
		flame_sprite.scale.y = remap(speed, 0, SPEED_MAX, 0, 1.5)
	
	velocity = delta * speed * calc_direction().normalized()
	position += velocity

func process_space_movement(delta: float) -> void:
	var local_speed: float = 0
	if Input.is_action_pressed("ui_left"):
		rotation_speed -= SPACE_ROTATION_SPEED_STEP
	if Input.is_action_pressed("ui_right"):
		rotation_speed += SPACE_ROTATION_SPEED_STEP
	if Input.is_action_pressed("ui_up"):
		local_speed = SPEED_STEP * 10
	
	rotation_speed = min(rotation_speed, ROTATION_SPEED_MAX)
	ship.rotation += rotation_speed
	direction += calc_direction() * local_speed
	speed = direction.length()
	position += delta * direction
	velocity = delta * direction

# И для простого, и для инерционного движения
func loop_position() -> void:
	if global_position.x > window.size.x:
		global_position.x = 0
	if global_position.y > window.size.y:
		global_position.y = 0
	if global_position.x < 0:
		global_position.x = window.size.x
	if global_position.y < 0:
		global_position.y = window.size.y

# Только для инерционного движения
func limit_position() -> void:
	if global_position.x > window.size.x or global_position.x < 0:
		direction.x *= -1
	if global_position.y > window.size.y or global_position.y < 0:
		direction.y *= -1

func _process(delta: float) -> void:
	process_shield(delta)
	#process_simple_movement(delta)
	process_space_movement(delta)
	process_flame()
	loop_position()
	#limit_position()

func damage_received() -> void:
	shield_timer = 0
	if shield_sprite.visible:
		shield_sprite.visible = false
	else:
		pass
		#visible = false
