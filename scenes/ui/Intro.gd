extends Control

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@export var next_scene_path: String = "res://scenes/Level1.tscn"
var next_scene: PackedScene = preload("res://scenes/Level1.tscn")

func _ready() -> void:
    # 播放 Intro 动画
    if animation_player:
        # 确保动画库已加载
        if animation_player.has_animation("intro"):
            animation_player.play("intro")
            animation_player.animation_finished.connect(_on_intro_finished)
        else:
            print("警告: 找不到intro动画，直接跳转到游戏")
            # 如果找不到动画，直接跳转
            _skip_intro()

func _skip_intro() -> void:
    # 直接跳转到游戏
    if next_scene:
        get_tree().change_scene_to_packed(next_scene)
        return
    # 后备：通过 GameManager 启动游戏（加载第一关）
    var gm = GameManager
    if gm and gm.has_method("start_game"):
        gm.start_game()
    else:
        get_tree().change_scene_to_file(next_scene_path)

func _on_intro_finished(anim_name: String) -> void:
    if anim_name != "intro":
        return
    # 动画完成后跳转到游戏
    _skip_intro()
