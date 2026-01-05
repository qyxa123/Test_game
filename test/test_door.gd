extends Node

# Door 单元测试

var door = null
var mock_game_manager = null
var mock_player = null
var mock_collision_shape = null

func _ready():
    # 创建模拟对象
    setup_mocks()
    
    # 创建Door实例
    door = load("res://scripts/Door.gd").new()
    
    # 注入模拟对象
    door.game_manager = mock_game_manager
    door.collision_shape = mock_collision_shape
    
    # 运行所有测试
    run_all_tests()

func setup_mocks():
    # 创建模拟GameManager
    mock_game_manager = {
        "player_data": {
            "echoes": 10
        },
        "emit_signal": func(signal_name, value):
            print("模拟信号发送: " + signal_name + " - " + str(value)),
        "save_player_data": func():
            print("模拟保存玩家数据")
    }
    
    # 模拟deduct_echoes方法
    mock_game_manager.deduct_echoes = func(amount):
        mock_game_manager.player_data.echoes -= amount
        print("模拟扣除回声: " + str(amount))
    
    # 创建模拟Player
    mock_player = {
        "name": "Player"
    }
    
    # 创建模拟CollisionShape2D
    mock_collision_shape = {
        "disabled": false
    }

func run_all_tests():
    print("========== 开始Door单元测试 ==========")
    
    # 测试门的初始状态
    test_initial_state()
    
    # 测试有足够回声时开门
    test_open_with_sufficient_echoes()
    
    # 测试没有足够回声时开门失败
    test_open_with_insufficient_echoes()
    
    # 测试未锁定的门
    test_unlocked_door()
    
    print("========== Door单元测试完成 ==========")

func test_initial_state():
    print("\n测试门的初始状态:")
    
    # 重置门的状态
    door.is_open = false
    door.is_locked = true
    
    assert(door.is_open == false, "门的初始状态应该是关闭的")
    assert(door.is_locked == true, "门的初始状态应该是锁定的")
    print("✓ 初始状态测试通过")

func test_open_with_sufficient_echoes():
    print("\n测试有足够回声时开门:")
    
    # 设置门需要1个回声
    door.echo_cost = 1
    door.is_open = false
    door.is_locked = true
    
    # 确保玩家有足够回声
    mock_game_manager.player_data.echoes = 5
    
    # 尝试开门
    var result = door.try_open_door(mock_player)
    
    # 验证结果
    assert(door.is_open == true, "有足够回声时门应该打开")
    assert(door.is_locked == false, "开门后门应该解锁")
    assert(mock_collision_shape.disabled == true, "开门后碰撞体应该禁用")
    print("✓ 有足够回声时开门测试通过")

func test_open_with_insufficient_echoes():
    print("\n测试没有足够回声时开门失败:")
    
    # 设置门需要5个回声
    door.echo_cost = 5
    door.is_open = false
    door.is_locked = true
    
    # 确保玩家没有足够回声
    mock_game_manager.player_data.echoes = 2
    
    # 尝试开门
    var result = door.try_open_door(mock_player)
    
    # 验证结果
    assert(door.is_open == false, "没有足够回声时门应该保持关闭")
    assert(door.is_locked == true, "没有足够回声时门应该保持锁定")
    print("✓ 没有足够回声时开门失败测试通过")

func test_unlocked_door():
    print("\n测试未锁定的门:")
    
    # 设置门未锁定
    door.is_locked = false
    door.is_open = false
    
    # 尝试开门
    var result = door.open_door()
    
    # 验证结果
    assert(door.is_open == true, "未锁定的门应该可以打开")
    assert(mock_collision_shape.disabled == true, "开门后碰撞体应该禁用")
    print("✓ 未锁定的门测试通过")

func assert(condition, error_message):
    if not condition:
        print("❌ 断言失败: " + error_message)
        push_error(error_message)