extends Node2D

@onready var player: Node2D = get_node("Player")
@onready var obstacle: Node2D = get_node("Obstacle/AsteroidArea")
@onready var enemy: Node2D = get_node("Enemy")
@onready var enemy2: Node2D = get_node("Enemy2")

var targets: Array[Node2D] = []

func _ready() -> void:
	obstacle.damaged.connect(player.damage_received)
	targets.append(player)
	targets.append(obstacle)
	targets.append(enemy)
	targets.append(enemy2)

func _process(delta: float) -> void:
	#enemy.seek(player.global_position)
	#enemy.flee(obstacle.global_position)
	#enemy.separation(targets)
	#enemy2.separation(targets)
	#enemy.alignment(targets)
	#enemy2.alignment(targets)
	enemy.cohesion(targets)
	enemy2.cohesion(targets)
	enemy.avoidance(targets)
	enemy2.avoidance(targets)
