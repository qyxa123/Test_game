extends Control

# MainMenu.gd

@onready var animation_player = $AnimationPlayer
var intro_scene: PackedScene = preload("res://scenes/ui/Intro.tscn")

func _ready():
    # Ensure the mouse cursor is visible on the main menu
    Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    animation_player.play("fade_in")

func _on_new_game_button_pressed():
    # Logic to start a new game
    # For now, this will load the first level
    animation_player.play("fade_out")
    await animation_player.animation_finished
    # 切换到 Intro 过渡场景，播放3-5秒动画后进入游戏
    if intro_scene:
        get_tree().change_scene_to_packed(intro_scene)
    else:
        # 直接通过GameManager启动新游戏
        var game_manager = get_node("/root/GameManager")
        if game_manager and game_manager.has_method("start_new_game"):
            game_manager.start_new_game()
        else:
            # 后备方案：直接加载第一关
            get_tree().change_scene_to_file("res://scenes/Level1.tscn")

func _on_load_game_button_pressed():
    # Logic to load a saved game
    var game_manager = GameManager
    if game_manager:
        game_manager.load_game()

var settings_menu_scene = preload("res://scenes/ui/SettingsMenu.tscn")

func _on_settings_button_pressed():
    # Logic to open the settings menu
    var settings_menu = settings_menu_scene.instantiate()
    add_child(settings_menu)
    hide()

func _on_quit_button_pressed():
    # Logic to quit the game
    get_tree().quit()
