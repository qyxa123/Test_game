extends Node2D

@export var echo_lifetime := 0.8
@export var max_visual_echoes := 20
var _echo_nodes: Array = []

@onready var player: Node2D = null

func _ready():
    player = get_tree().get_first_node_in_group("Player")
    if player == null:
        push_warning("EchoManager: Player not found in scene tree.")

func _process(delta):
    if player == null:
        player = get_tree().get_first_node_in_group("Player")
        return
    if not player.has_method("get_echo_snapshots"):
        return
    var snaps = player.get_echo_snapshots()
    if snaps.is_empty():
        return
    # 取最近的若干快照生成影像
    var count = min(snaps.size(), max_visual_echoes)
    var start_idx = snaps.size() - count
    for i in range(start_idx, snaps.size()):
        var info = snaps[i]
        _spawn_echo_sprite(info.pos)

func _spawn_echo_sprite(pos: Vector2):
    var s = Sprite2D.new()
    s.position = pos
    s.modulate = Color(1, 1, 1, 0.4)
    add_child(s)
    _echo_nodes.append(s)
    # 简易定时销毁
    var t = Timer.new()
    t.one_shot = true
    t.wait_time = echo_lifetime
    add_child(t)
    t.timeout.connect(func():
        if is_instance_valid(s): s.queue_free()
        if is_instance_valid(t): t.queue_free()
    )
    t.start()

