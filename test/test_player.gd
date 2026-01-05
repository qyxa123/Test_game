extends Node

# Player 单元测试

var player_scene = preload("res://scenes/Player.tscn")
var player = null

func _ready():
    # 只有在启用测试模式时才运行测试
    if OS.has_environment("RUN_TESTS") or ProjectSettings.get_setting("debug/run_tests", false):
        print("测试模式已启用，开始运行Player测试...")
        run_all_tests()
    else:
        print("测试模式未启用，跳过Player测试")

func run_all_tests():
    print("========== 开始Player单元测试 ==========")
    
    # 测试移动控制
    test_movement_control()
    
    # 测试跳跃系统
    test_jump_system()
    
    # 测试状态管理
    test_state_management()
    
    print("========== Player单元测试完成 ==========")

func setup_player():
    # 创建Player实例
    player = player_scene.instantiate()
    # 将玩家添加到场景树中，以便_physics_process可以被调用
    get_tree().get_root().add_child(player)
    player.global_position = Vector2.ZERO

func teardown_player():
    if is_instance_valid(player):
        player.queue_free()
        player = null

func test_movement_control():
    print("\n测试移动控制:")
    
    # 测试向右移动
    setup_player()
    var initial_position = player.global_position
    # 模拟向右移动输入
    Input.action_press("move_right")
    # 模拟物理帧
    await get_tree().create_timer(0.1).timeout
    player._physics_process(0.1)
    Input.action_release("move_right")
    assert(player.global_position.x > initial_position.x, "向右移动应该增加x坐标")
    print("✓ 向右移动测试通过")
    teardown_player()
    
    # 测试向左移动
    setup_player()
    initial_position = player.global_position
    # 模拟向左移动输入
    Input.action_press("move_left")
    # 模拟物理帧
    await get_tree().create_timer(0.1).timeout
    player._physics_process(0.1)
    Input.action_release("move_left")
    assert(player.global_position.x < initial_position.x, "向左移动应该减小x坐标")
    print("✓ 向左移动测试通过")
    teardown_player()

func test_jump_system():
    print("\n测试跳跃系统:")
    
    setup_player()
    # 确保玩家在地面上
    player.global_position = Vector2(0, 100) # 将玩家放在一个可以下落的位置
    player._physics_process(0.1) # 模拟一帧让玩家落地
    await get_tree().create_timer(0.1).timeout
    player._physics_process(0.1)

    var initial_position = player.global_position
    
    # 模拟跳跃输入
    Input.action_press("jump")
    await get_tree().create_timer(0.1).timeout
    player._physics_process(0.1)
    Input.action_release("jump")
    
    assert(player.global_position.y < initial_position.y, "跳跃应该减小y坐标")
    print("✓ 跳跃基本功能测试通过")
    teardown_player()

func test_state_management():
    print("\n测试状态管理:")
    
    setup_player()
    # 测试地面状态
    player.global_position = Vector2(0, 100)
    player._physics_process(0.1)
    await get_tree().create_timer(0.1).timeout
    player._physics_process(0.1)
    assert(player.is_on_floor(), "在地面上时 is_on_floor() 应该为 true")
    print("✓ 地面状态测试通过")
    
    # 测试空中状态
    Input.action_press("jump")
    player._physics_process(0.1)
    Input.action_release("jump")
    await get_tree().create_timer(0.1).timeout
    player._physics_process(0.1)
    assert(!player.is_on_floor(), "在空中时 is_on_floor() 应该为 false")
    print("✓ 空中状态测试通过")
    teardown_player()

func assert(condition, error_message):
    if not condition:
        print("❌ 断言失败: " + error_message)
        push_error(error_message)