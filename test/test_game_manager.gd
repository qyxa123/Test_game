extends Node

# GameManager 单元测试

var game_manager = null

func _ready():
    # 获取对自动加载的GameManager的引用
    game_manager = GameManager
    
    # 运行所有测试
    run_all_tests()

func run_all_tests():
    print("========== 开始GameManager单元测试 ==========")
    
    # 测试游戏状态管理
    test_game_state_management()
    
    # 测试玩家数据管理
    test_player_data_management()
    
    # 测试成就系统
    test_achievement_system()
    
    # 测试屏幕特效
    test_screen_effects()
    
    print("========== GameManager单元测试完成 ==========")

func test_game_state_management():
    print("\n测试游戏状态管理:")
    
    # 初始状态检查
    assert(game_manager.current_state == game_manager.GameState.MENU, "初始状态应该是MENU")
    print("✓ 初始状态检查通过")
    
    # 状态转换测试
    game_manager.start_game()
    assert(game_manager.current_state == game_manager.GameState.PLAYING, "开始游戏后状态应该是PLAYING")
    print("✓ 开始游戏状态转换通过")
    
    game_manager.pause_game()
    assert(game_manager.current_state == game_manager.GameState.PAUSED, "暂停游戏后状态应该是PAUSED")
    print("✓ 暂停游戏状态转换通过")
    
    game_manager.resume_game()
    assert(game_manager.current_state == game_manager.GameState.PLAYING, "恢复游戏后状态应该是PLAYING")
    print("✓ 恢复游戏状态转换通过")
    
    # 重置状态用于其他测试
    game_manager.current_state = game_manager.GameState.MENU

func test_player_data_management():
    print("\n测试玩家数据管理:")
    
    # 保存初始数据用于重置
    var initial_health = game_manager.player_data.health
    var initial_max_health = game_manager.player_data.max_health
    var initial_score = game_manager.player_data.score
    var initial_coins = game_manager.player_data.coins
    var initial_echoes = game_manager.player_data.echoes
    
    # 分数测试
    game_manager.add_score(100)
    assert(game_manager.player_data.score == initial_score + 100, "分数添加不正确")
    print("✓ 分数添加测试通过")
    
    # 金币测试
    game_manager.add_coins(50)
    assert(game_manager.player_data.coins == initial_coins + 50, "金币添加不正确")
    print("✓ 金币添加测试通过")
    
    # 回声测试
    game_manager.add_echoes(10)
    assert(game_manager.player_data.echoes == initial_echoes + 10, "回声添加不正确")
    print("✓ 回声添加测试通过")
    
    # 生命值测试
    game_manager.update_player_health(1)
    assert(game_manager.player_data.health == min(initial_health + 1, initial_max_health), "生命值增加不正确")
    print("✓ 生命值增加测试通过")
    
    game_manager.update_player_health(-1)
    assert(game_manager.player_data.health == initial_health, "生命值减少不正确")
    print("✓ 生命值减少测试通过")
    
    # 重置玩家数据用于其他测试
    game_manager.player_data.health = initial_health
    game_manager.player_data.score = initial_score
    game_manager.player_data.coins = initial_coins
    game_manager.player_data.echoes = initial_echoes

func test_achievement_system():
    print("\n测试成就系统:")
    
    # 保存初始成就状态
    var initial_achievements = game_manager.achievements.duplicate(true)
    
    # 解锁成就测试
    game_manager.unlock_achievement("first_jump")
    assert(game_manager.achievements["first_jump"].unlocked == true, "成就解锁失败")
    print("✓ 成就解锁测试通过")
    
    # 成就进度更新测试
    game_manager.update_achievement_progress("collect_coins", 50)
    assert(game_manager.achievements["collect_coins"].progress == 50, "成就进度更新失败")
    print("✓ 成就进度更新测试通过")
    
    # 进度达到目标时自动解锁
    game_manager.update_achievement_progress("collect_coins", 60)  # 总共110，超过目标100
    assert(game_manager.achievements["collect_coins"].unlocked == true, "进度达到目标时应该自动解锁成就")
    print("✓ 进度达标自动解锁测试通过")
    
    # 重置成就状态
    game_manager.achievements = initial_achievements

func test_screen_effects():
    print("\n测试屏幕特效:")
    
    # 初始化特效参数
    game_manager.screen_flash_duration = 0
    game_manager.screen_flash_color = Color(1, 1, 1, 0)
    
    # 屏幕闪光测试
    game_manager.flash_screen(Color(1, 1, 0, 0.5), 0.1)
    assert(game_manager.screen_flash_duration == 0.1, "屏幕闪光持续时间设置不正确")
    assert(game_manager.screen_flash_color == Color(1, 1, 0, 0.5), "屏幕闪光颜色设置不正确")
    print("✓ 屏幕闪光测试通过")
    
    # 重置特效参数
    game_manager.screen_flash_duration = 0
    game_manager.screen_flash_color = Color(1, 1, 1, 0)

func assert(condition, error_message):
    if not condition:
        print("❌ 断言失败: " + error_message)
        push_error(error_message)
    
func _process(delta):
    # 在真实游戏中，这里可以处理一些需要帧更新的测试
    pass