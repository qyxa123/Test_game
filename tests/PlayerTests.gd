extends "res://tests/TestRunner.gd"

# Player 测试套件

var player: CharacterBody2D

func _ready():
    # 在运行测试前准备测试环境
    # 加载玩家场景
    var player_scene = load("res://scenes/Player.tscn")
    if not player_scene:
        print("错误：无法加载玩家场景")
        return
    
    player = player_scene.instantiate()
    add_child(player)

func test_player_initial_state():
    # 测试玩家初始状态
    assert_is_not_null(player, "玩家实例不应为null")
    assert_equal(player.is_on_floor(), true, "玩家初始应在地面上")
    assert_equal(player.velocity, Vector2.ZERO, "玩家初始速度应为零")
    return true

func test_player_jump():
    # 测试玩家跳跃
    # 模拟输入
    Input.action_press("jump")
    
    # 等待一帧物理处理
    await get_tree().physics_frame
    
    # 断言
    assert_true(player.velocity.y < 0, "跳跃后Y轴速度应为负")
    
    # 清理输入
    Input.action_release("jump")
    return true

func test_player_move_right():
    # 测试玩家向右移动
    # 模拟输入
    Input.action_press("move_right")
    
    # 等待一帧物理处理
    await get_tree().physics_frame
    
    # 断言
    assert_true(player.velocity.x > 0, "向右移动后X轴速度应为正")
    
    # 清理输入
    Input.action_release("move_right")
    return true

func test_player_dash():
    # 测试玩家冲刺
    # 模拟输入
    Input.action_press("dash")
    
    # 等待一帧物理处理
    await get_tree().physics_frame
    
    # 断言
    assert_true(player.is_dashing, "冲刺后 is_dashing 应为 true")
    
    # 清理输入
    Input.action_release("dash")
    return true
