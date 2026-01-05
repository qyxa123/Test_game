extends Node

@export var projectile_scene: PackedScene
@export var pool_size: int = 32
var pool: Array = []

func _ready():
    if projectile_scene == null:
        push_warning("ProjectilePool: projectile_scene not assigned")
        return
    for i in pool_size:
        var p = projectile_scene.instantiate()
        p.visible = false
        p.set_physics_process(false)
        add_child(p)
        pool.append(p)

func get_projectile() -> Node:
    for p in pool:
        if not p.visible:
            p.visible = true
            p.set_physics_process(true)
            return p
    # expand if none available
    var newp = projectile_scene.instantiate()
    add_child(newp)
    pool.append(newp)
    return newp

func release_projectile(p: Node) -> void:
    if p:
        p.visible = false
        p.set_physics_process(false)
