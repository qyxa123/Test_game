extends CanvasLayer

# UI引用
onready var main_menu = $MainMenu
onready var pause_menu = $PauseMenu
onready var game_hud = $GameHUD
onready var game_over_screen = $GameOverScreen
onready var victory_screen = $VictoryScreen
onready var dialogue_box = $DialogueBox

# 游戏管理器引用
var game_manager = null

func _ready():
    # 寻找游戏管理器
    game_manager = GameManager
    
    # 初始显示主菜单
    show_main_menu()
    
    # 隐藏其他UI
    pause_menu.visible = false
    game_hud.visible = false
    game_over_screen.visible = false
    victory_screen.visible = false
    dialogue_box.visible = false
    
    # 连接信号
    GameManager.player_health_changed.connect(update_health_display)
    GameManager.score_updated.connect(update_score_display)
    GameManager.coins_updated.connect(update_coins_display)
    GameManager.game_paused.connect(show_pause_menu)
    GameManager.game_resumed.connect(hide_pause_menu)

    

func show_main_menu():
    # 显示主菜单
    main_menu.visible = true
    $MainMenu/StartButton.grab_focus()

func hide_main_menu():
    # 隐藏主菜单
    main_menu.visible = false

func show_pause_menu():
    # 显示暂停菜单
    pause_menu.visible = true
    $PauseMenu/ResumeButton.grab_focus()

func hide_pause_menu():
    # 隐藏暂停菜单
    pause_menu.visible = false

func show_game_hud():
    # 显示游戏HUD
    game_hud.visible = true

func hide_game_hud():
    # 隐藏游戏HUD
    game_hud.visible = false

func show_game_over():
    # 显示游戏结束画面
    game_over_screen.visible = true
    $GameOverScreen/RestartButton.grab_focus()

func hide_game_over():
    # 隐藏游戏结束画面
    game_over_screen.visible = false

func show_victory():
    # 显示胜利画面
    victory_screen.visible = true
    $VictoryScreen/NextLevelButton.grab_focus()

func hide_victory():
    # 隐藏胜利画面
    victory_screen.visible = false

func show_dialogue(speaker, text, choices = [])
    # 显示对话框
    dialogue_box.visible = true
    $DialogueBox/SpeakerLabel.text = speaker
    $DialogueBox/TextLabel.text = text
    
    # 处理对话选项
    var choices_vbox = $DialogueBox/ChoicesVBox
    choices_vbox.clear()
    
    if choices.empty():
        # 如果没有选项，添加一个继续按钮
        var continue_button = Button.new()
        continue_button.text = "继续"
        continue_button.connect("pressed", self, "hide_dialogue")
        choices_vbox.add_child(continue_button)
        continue_button.grab_focus()
    else:
        # 添加选项按钮
        for i in range(choices.size()):
            var choice_button = Button.new()
            choice_button.text = choices[i]
            choice_button.connect("pressed", self, "on_dialogue_choice", [i])
            choices_vbox.add_child(choice_button)
        
        if choices_vbox.get_child_count() > 0:
            choices_vbox.get_child(0).grab_focus()

func hide_dialogue():
    # 隐藏对话框
    dialogue_box.visible = false
    dialogue_box.visible = false

func on_dialogue_choice(choice_index):
    # 处理对话选择
    hide_dialogue()
    # 这里可以根据选择索引执行相应的逻辑
    # 可以通过信号通知GameManager或其他节点
    if game_manager:
        game_manager.on_dialogue_choice_made(choice_index)

func update_health_display(new_health):
    # 更新生命值显示
    var health_text = str(new_health) + "/" + str(game_manager.player_data.max_health)
    $GameHUD/HealthLabel.text = "生命: " + health_text

func update_score_display(new_score):
    # 更新分数显示
    $GameHUD/ScoreLabel.text = "分数: " + str(new_score)

func update_coins_display(new_coins):
    # 更新金币显示
    $GameHUD/CoinsLabel.text = "金币: " + str(new_coins)

func update_level_display(level):
    # 更新等级显示
    $GameHUD/LevelLabel.text = "等级: " + str(level)

func update_experience_display(current_exp, required_exp):
    # 更新经验显示
    var exp_text = str(current_exp) + "/" + str(required_exp)
    $GameHUD/ExperienceLabel.text = "经验: " + exp_text
    
    # 更新经验条
    var exp_percent = float(current_exp) / required_exp
    $GameHUD/ExperienceBar/ProgressBar.value = exp_percent * 100

func show_notification(message, duration = 2.0):
    # 显示通知
    var notification = NotificationLabel.new()
    notification.text = message
    add_child(notification)
    
    # 设置位置和样式
    notification.rect_position = Vector2(
        (get_viewport_rect().size.x - notification.rect_min_size.x) / 2,
        50
    )
    
    # 自动隐藏
    yield(get_tree().create_timer(duration), "timeout")
    notification.queue_free()



# 按钮回调函数
func _on_StartButton_pressed():
    if game_manager:
        game_manager.start_game()

func _on_QuitButton_pressed():
    get_tree().quit()

func _on_ResumeButton_pressed():
    if game_manager:
        game_manager.resume_game()

func _on_RestartButton_pressed():
    if game_manager:
        game_manager.start_game()

func _on_NextLevelButton_pressed():
    # 加载下一关（通过 LevelManager 的 next_level 或直接调用 GameManager）
    var level_manager = get_tree().get_root().find_child("LevelManager", true, false)
    if level_manager and level_manager.has_method("_load_next_level"):
        level_manager._load_next_level()
    elif GameManager and GameManager.current_level != "":
        # 简单策略：尝试加载 Level2，如果存在
        var next_path = "res://scenes/Level2.tscn"
        if ResourceLoader.exists(next_path):
            GameManager.load_level(next_path)
        else:
            push_warning("Next level not found; staying on current level.")
