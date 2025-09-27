extends Node2D

@onready var player: Node2D = get_node("Player")
@onready var obstacle: Node2D = get_node("Obstacle/AsteroidArea")
@onready var enemy: Node2D = get_node("Enemy")

func _ready() -> void:
	obstacle.damaged.connect(player.damage_received)

func _process(delta: float) -> void:
	#enemy.seek(player.global_position)
	enemy.flee(obstacle.global_position)
