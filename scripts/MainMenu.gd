extends Node2D

# 配置变量
@export var first_level_path = "res://scenes/Level1.tscn"

# 节点引用
var game_manager: Node2D
var animation_player: AnimationPlayer
var title_label: Label
var start_button: Button
var level_select_button: Button
var exit_button: Button

# 状态变量
var is_loading = false

func _ready() -> void:
    # 获取节点引用
    game_manager = GameManager
    animation_player = $AnimationPlayer
    title_label = $Title
    start_button = $StartButton
    level_select_button = $LevelSelectButton
    exit_button = $ExitButton
    
    # 开始菜单动画
    animation_player.play("menu_loop")
    
    # 添加标题动画效果
    animate_title()
    
    # 检查游戏存档
    check_save_data()

func _process(delta: float) -> void:
    # 可以添加菜单的持续效果
    pass

func _on_start_button_pressed() -> void:
    # 防止重复加载
    if is_loading:
        return
    
    is_loading = true
    
    # 播放按钮音效
    play_ui_sound("click")
    
    # 添加加载动画效果
    fade_out_menu()
    
    # 等待淡出动画完成后加载第一关
    await get_tree().create_timer(0.5).timeout
    
    # 加载第一个关卡
    load_level(first_level_path)

func _on_level_select_button_pressed() -> void:
    # 播放按钮音效
    play_ui_sound("select")
    
    # 显示关卡选择界面
    show_level_select()

func _on_exit_button_pressed() -> void:
    # 播放按钮音效
    play_ui_sound("back")
    
    # 确认退出游戏
    var dialog = ConfirmationDialog.new()
    dialog.title = "确认退出"
    dialog.dialog_text = "确定要退出游戏吗？"
    dialog.size = Vector2(400, 200)
    dialog.connect("confirmed", Callable(self, "exit_game"))
    add_child(dialog)
    dialog.popup_centered()

func load_level(level_path: String) -> void:
    # 加载指定的关卡场景
    if level_path and ResourceLoader.exists(level_path):
        var packed_scene = ResourceLoader.load(level_path)
        if packed_scene:
            # 更换当前场景
            get_tree().change_scene_to_packed(packed_scene)
        else:
            push_error("无法加载关卡: " + level_path)
            is_loading = false
    else:
        push_error("关卡路径不存在: " + str(level_path))
        is_loading = false

func show_level_select() -> void:
    # 创建关卡选择界面
    var level_select = Control.new()
    level_select.custom_minimum_size = Vector2(800, 600)
    level_select.add_theme_stylebox_override("panel", create_background_stylebox())
    
    # 添加标题
    var select_title = Label.new()
    select_title.text = "选择关卡"
    select_title.rect_position = Vector2(400, 100)
    select_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    select_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
    select_title.add_theme_font_size_override("font_size", 40)
    select_title.custom_colors.font_color = Color(1.0, 0.8, 0.2, 1.0)
    select_title.add_theme_font_override("font", title_label.get_font("font"))
    level_select.add_child(select_title)
    
    # 添加关卡按钮
    var levels = [
        {name = "关卡 1: 初始探索", path = "res://scenes/Level1.tscn", position = Vector2(400, 200)},
        {name = "关卡 2: 高级挑战", path = "res://scenes/Level2.tscn", position = Vector2(400, 300)}
    ]
    
    for level in levels:
        var button = Button.new()
        button.text = level.name
        button.rect_position = Vector2(level.position.x - 150, level.position.y - 25)
        button.custom_minimum_size = Vector2(300, 50)
        button.connect("pressed", Callable(self, "on_level_button_pressed").bind(level.path))
        level_select.add_child(button)
        
    # 添加返回按钮
    var back_button = Button.new()
    back_button.text = "返回"
    back_button.rect_position = Vector2(400 - 100, 450)
    back_button.custom_minimum_size = Vector2(200, 50)
    back_button.connect("pressed", Callable(self, "hide_level_select").bind(level_select))
    level_select.add_child(back_button)
    
    # 添加到场景
    add_child(level_select)
    level_select.move_to_front()

func on_level_button_pressed(level_path: String) -> void:
    # 播放按钮音效
    play_ui_sound("select")
    
    # 加载选择的关卡
    load_level(level_path)

func hide_level_select(level_select: Control) -> void:
    # 播放按钮音效
    play_ui_sound("back")
    
    # 移除关卡选择界面
    level_select.queue_free()

func play_ui_sound(sound_type: String) -> void:
    # 播放UI音效（如果有GameManager）
    if game_manager and game_manager.has_method("play_ui_sound"):
        game_manager.play_ui_sound(sound_type)

func fade_out_menu() -> void:
    # 创建淡出效果
    var tween = create_tween()
    tween.tween_property(title_label, "modulate:a", 0.0, 0.5)
    tween.tween_property(start_button, "modulate:a", 0.0, 0.5)
    tween.tween_property(level_select_button, "modulate:a", 0.0, 0.5)
    tween.tween_property(exit_button, "modulate:a", 0.0, 0.5)

func animate_title() -> void:
    # 创建标题动画效果
    var tween = create_tween().set_loops()
    tween.tween_property(title_label, "modulate:a", 0.8, 1.5)
    tween.tween_property(title_label, "modulate:a", 1.0, 1.5)

func create_background_stylebox() -> StyleBoxFlat:
    # 创建背景样式
    var style = StyleBoxFlat.new()
    style.bg_color = Color(0.1, 0.1, 0.2, 0.9)
    style.border_color = Color(1.0, 0.8, 0.2, 0.5)
    style.border_width_all = 2
    return style

func exit_game() -> void:
    # 退出游戏
    get_tree().quit()

func check_save_data() -> void:
    # 检查游戏存档
    if game_manager and game_manager.has_method("load_save_data"):
        game_manager.load_save_data()
        
        # 检查是否有存档，如果有，可以启用继续游戏按钮
        if game_manager.has_method("has_save_data") and game_manager.has_save_data():
            # 可以在这里添加继续游戏按钮
            pass

func _input(event: InputEvent) -> void:
    # 处理键盘输入
    if event is InputEventKey and event.pressed:
        match event.keycode:
            Key.KEY_ESCAPE:
                # ESC键退出游戏
                _on_exit_button_pressed()
            Key.KEY_ENTER, Key.KEY_SPACE:
                # 回车键或空格键开始游戏
                _on_start_button_pressed()
            Key.KEY_L:
                # L键打开关卡选择
                _on_level_select_button_pressed()
