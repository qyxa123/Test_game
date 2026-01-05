extends CharacterBody2D

# 飞行敌人脚本

@export var health = 50
@export var damage = 15
@export var speed = 75

@onready var player = get_node("/root/World/Player")

func _physics_process(delta):
    if player:
        var direction = (player.global_position - global_position).normalized()
        velocity = direction * speed
        move_and_slide()

func take_damage(amount):
    health -= amount
    if health <= 0:
        die()

func die():
    GameManager.add_score(50)
    queue_free()
