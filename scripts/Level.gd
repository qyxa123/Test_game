extends Node2D

# 关卡生成脚本

@onready var tile_map = $TileMap

var level_width = 200
var level_height = 50
var ground_level = 30

const BossScene = preload("res://scenes/Boss.tscn")

func _ready():
    generate_level()

func generate_level():
    # 清除现有的 tilemap
    tile_map.clear()

    # 创建地面
    for x in range(level_width):
        tile_map.set_cell(0, Vector2i(x, ground_level), 0, Vector2i(0, 0))

    # 使用随机游走创建平台
    var current_pos = Vector2(10, ground_level - 5)
    for i in range(50): # 创建 50 个平台段
        var length = randi_range(5, 15)
        for j in range(length):
            tile_map.set_cell(0, Vector2i(current_pos.x + j, current_pos.y), 0, Vector2i(0, 0))
        
        current_pos.x += length + randi_range(5, 10)
        current_pos.y += randi_range(-2, 3)
        current_pos.y = clamp(current_pos.y, 10, ground_level - 3)

    spawn_boss()

func spawn_boss():
    var boss = BossScene.instantiate()
    boss.position = Vector2(level_width * 16 - 200, ground_level * 16 - 200) # 假设 tile size 是 16
    add_child(boss)
