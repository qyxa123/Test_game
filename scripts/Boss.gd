extends CharacterBody2D

@export var health = 100
@export var damage = 20
@export var speed = 100

var player
var attack_patterns = ["shoot", "charge", "spawn_minions"]
var current_attack_pattern = "shoot"
var attack_timer

func _ready():
    player = get_tree().get_first_node_in_group("player")
    attack_timer = Timer.new()
    attack_timer.wait_time = 3.0
    attack_timer.one_shot = false
    attack_timer.connect("timeout", Callable(self, "switch_attack_pattern"))
    add_child(attack_timer)
    attack_timer.start()

func _physics_process(delta):
    if player:
        var direction = (player.global_position - global_position).normalized()
        velocity = direction * speed
        move_and_slide()

    match current_attack_pattern:
        "shoot":
            shoot_attack()
        "charge":
            charge_attack()
        "spawn_minions":
            spawn_minions_attack()

func switch_attack_pattern():
    current_attack_pattern = attack_patterns[randi() % attack_patterns.size()]
    print("Boss switched to attack pattern: ", current_attack_pattern)

func take_damage(amount):
    health -= amount
    if health <= 0:
        die()

func die():
    queue_free()

# --- Minimal attack implementations ---
func shoot_attack():
    if not player:
        return
    if GameManager and GameManager.has_method("get_projectile_pool"):
        var pool = GameManager.get_projectile_pool()
        if pool:
            var p = pool.get_projectile()
            if p:
                p.global_position = global_position
                p.direction = (player.global_position - global_position).normalized()
                get_parent().add_child(p)

func charge_attack():
    if not player:
        return
    # Briefly increase speed to simulate a charge
    var original_speed = speed
    speed = original_speed * 2.0
    await get_tree().create_timer(0.5).timeout
    speed = original_speed

func spawn_minions_attack():
    var enemy_scene_path = "res://scenes/Enemy.tscn"
    if ResourceLoader.exists(enemy_scene_path):
        var packed = ResourceLoader.load(enemy_scene_path)
        if packed:
            for offset in [Vector2(32, 0), Vector2(-32, 0)]:
                var inst = packed.instantiate()
                inst.global_position = global_position + offset
                get_parent().add_child(inst)
    else:
        push_warning("Boss: Enemy.tscn missing, cannot spawn minions.")
