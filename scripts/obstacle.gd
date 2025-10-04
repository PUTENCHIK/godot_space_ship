extends Area2D

signal damaged

var speed_max = 100
var angular_velocity: float = 1.0
var velocity: Vector2 = Vector2(0, 0)
var random = RandomNumberGenerator.new()
@onready var window = get_parent().get_window()
@onready var size = get_node("AsteroidSprite").texture.get_size()

func _on_area_entered(area: Area2D) -> void:
	if area.find_parent("Player"):
		damaged.emit()

func _ready() -> void:
	velocity = Vector2(random.randf_range(-speed_max, speed_max),
						random.randf_range(-speed_max, speed_max))
	angular_velocity = random.randf_range(1, 5)

func _process(delta: float) -> void:
	position += velocity * delta
	rotation += angular_velocity * delta
	
	if (global_position.x > window.size.x - size.x / 2 or
		global_position.x < size.x / 2):
		#print(position)
		velocity.x *= -1
	elif (global_position.y > window.size.y - size.y / 2 or
		global_position.y < size.y / 2):
		#print(position)
		velocity.y *= -1
