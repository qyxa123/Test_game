extends CharacterBody2D

# 远程敌人脚本

@export var health = 75
@export var damage = 10
@export var speed = 50
@export var attack_range = 300
@export var fire_rate = 1.5 # seconds

@onready var player = get_node("/root/World/Player")
var can_fire = true

var projectile_pool

func _ready():
    if GameManager and GameManager.has_method("get_projectile_pool"):
        projectile_pool = GameManager.get_projectile_pool()

func _physics_process(delta):
    if player:
        var direction_to_player = (player.global_position - global_position)
        var distance_to_player = direction_to_player.length()

        if distance_to_player > attack_range:
            var direction = direction_to_player.normalized()
            velocity = direction * speed
        else:
            velocity = Vector2.ZERO
            if can_fire:
                fire()

        move_and_slide()

func fire():
    if not projectile_pool:
        return

    can_fire = false
    var p = projectile_pool.get_projectile()
    if p:
        p.global_position = global_position
        p.direction = (player.global_position - global_position).normalized()
        get_parent().add_child(p)
    await get_tree().create_timer(1.0 / fire_rate).timeout
    can_fire = true

func take_damage(amount):
    health -= amount
    if health <= 0:
        die()

func die():
    GameManager.add_score(75)
    queue_free()
