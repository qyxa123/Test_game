extends Area2D

# 配置变量
@export var completion_sound = null
@export var required_collectibles = 0  # 需要收集的物品数量
@export var activation_delay = 1.0  # 激活延迟时间

# 状态变量
var is_active = true
var is_completing = false

# 节点引用
var sprite: Sprite2D
var portal_effect: GPUParticles2D
var completion_particles: GPUParticles2D
var trail_particles: GPUParticles2D
var animation_player: AnimationPlayer
var audio_player: AudioStreamPlayer2D
var level_complete_label: Label

# 引用
var level_manager = null
var game_manager = null

# 信号
signal level_completed

func _ready() -> void:
    # 获取节点引用
    sprite = $ExitVisual/Sprite2D
    portal_effect = $ExitVisual/PortalEffect
    completion_particles = $CompletionParticles
    trail_particles = $TrailParticles
    animation_player = $AnimationPlayer
    audio_player = $AudioStreamPlayer2D
    level_complete_label = $LevelCompleteLabel
    
    # 设置默认状态
    set_process(true)
    
    # 如果有完成音效，设置它
    if completion_sound:
        audio_player.stream = completion_sound
    
    # 添加到出口区域组（兼容两种命名）
    add_to_group("ExitArea")
    add_to_group("Exit")
    
    # 开始闲置动画
    animation_player.play("idle")
    
    # 尝试获取LevelManager引用
    level_manager = get_node_or_null("../LevelManager")
    if not level_manager and get_tree() and get_tree().current_scene:
        level_manager = get_tree().current_scene.get_node_or_null("LevelManager")
    
    # 获取GameManager引用
    game_manager = GameManager
    
    # 初始状态检查
    check_activation_requirements()

func _on_body_entered(body: Node2D) -> void:
    # 检查是否是玩家
    if (body.name == "Player" or body.is_in_group("Player")) and is_active and not is_completing:
        # 检查是否满足完成条件
        if check_completion_conditions():
            # 开始关卡完成流程
            complete_level(body)

func check_completion_conditions() -> bool:
    # 检查关卡完成条件
    # 1. 检查是否需要收集特定数量的物品
    if required_collectibles > 0:
        if game_manager:
            var current_collectibles = game_manager.get_collectibles_count()
            if current_collectibles < required_collectibles:
                return false
    
    # 2. 检查是否有其他自定义条件
    return true

func complete_level(player: Node2D) -> void:
    # 防止重复触发
    if is_completing:
        return
    
    is_completing = true
    
    # 播放完成动画
    animation_player.play("complete")
    
    # 发射完成粒子
    completion_particles.emitting = true
    trail_particles.emitting = true
    
    # 播放完成音效
    if audio_player.stream and not audio_player.playing:
        audio_player.play()
    
    # 显示关卡完成标签
    level_complete_label.visible = true
    var tween = create_tween()
    tween.tween_property(level_complete_label, "modulate:a", 1.0, 0.5)
    
    # 发射信号
    emit_signal("level_completed")
    
    # 调用LevelManager的完成关卡方法
    if level_manager:
        await get_tree().create_timer(activation_delay).timeout
        level_manager.complete_level()

func check_activation_requirements() -> void:
    # 检查激活要求并更新视觉状态
    var can_activate = check_completion_conditions()
    update_visual_state(can_activate)

func update_visual_state(can_activate: bool) -> void:
    # 根据激活状态更新视觉效果
    if can_activate:
        # 可以激活 - 明亮的视觉效果
        is_active = true
        sprite.modulate = Color(1.0, 0.8, 0.2, 1.0)
        portal_effect.modulate = Color(1.0, 0.8, 0.2, 1.0)
        portal_effect.amount = 200
    else:
        # 不能激活 - 暗淡的视觉效果
        is_active = false
        sprite.modulate = Color(0.4, 0.4, 0.6, 1.0)
        portal_effect.modulate = Color(0.4, 0.4, 0.6, 1.0)
        portal_effect.amount = 100

func _process(delta: float) -> void:
    # 持续检查激活要求
    if not is_completing:
        check_activation_requirements()

func _physics_process(delta: float) -> void:
    # 检查玩家是否在范围内
    if not is_completing:
        var player = get_player_in_range()
        if player and is_active:
            # 显示互动提示或增强视觉反馈
            intensify_effect()

func get_player_in_range() -> Node2D:
    # 检查范围内的玩家
    var bodies = get_overlapping_bodies()
    for body in bodies:
        if body.name == "Player" or body.is_in_group("Player"):
            return body
    return null

func intensify_effect() -> void:
    # 增强视觉效果以吸引玩家注意
    if is_active and not (animation_player.is_playing() and animation_player.current_animation == "complete"):
        # 可以添加额外的粒子效果或视觉反馈
        # 调整寿命以增强效果（Godot 4 无直接 speed 属性）
        portal_effect.lifetime = 2.5

func reset_effect() -> void:
    # 重置视觉效果
    portal_effect.lifetime = 2.0

func set_required_collectibles(count: int) -> void:
    # 设置需要收集的物品数量
    required_collectibles = max(0, count)
    check_activation_requirements()

func get_progress() -> float:
    # 获取当前完成进度
    if required_collectibles <= 0:
        return 1.0
    
    if game_manager:
        var current_collectibles = game_manager.get_collectibles_count()
        return min(1.0, float(current_collectibles) / required_collectibles)
    
    return 0.0

func _draw() -> void:
    # 可选择在调试模式下绘制激活范围
    if Engine.is_editor_hint() or OS.get_cmdline_args().has("debug"):
        draw_rect(Rect2(-30, -50, 60, 100), Color(0.2, 0.8, 0.2, 0.2))
        draw_rect(Rect2(-30, -50, 60, 100), Color(0.2, 0.8, 0.2, 0.5), 1)
        
        # 绘制进度指示器
        var progress = get_progress()
        draw_rect(Rect2(-25, -45, 50, progress * 90), Color(1.0, 0.8, 0.2, 0.3))

func reset_state() -> void:
    # 重置出口区域状态
    is_completing = false
    level_complete_label.visible = false
    level_complete_label.modulate.a = 0.0
    completion_particles.emitting = false
    trail_particles.emitting = false
    animation_player.play("idle")
    check_activation_requirements()
