extends Area2D

# 配置变量
@export var activation_radius = 40.0
@export var glow_intensity = 1.0
@export var activation_sound = null

# 状态变量
var is_active = false
var is_activated = false

# 节点引用
var sprite: Sprite2D
var glow_particles: GpuParticles2D
var activation_particles: GpuParticles2D
var trail_particles: GpuParticles2D
var animation_player: AnimationPlayer
var audio_player: AudioStreamPlayer2D

# 信号
signal reached(checkpoint)

def _ready() -> void:
    # 获取节点引用
    sprite = $Sprite2D
    glow_particles = $GlowParticles
    activation_particles = $ActivationParticles
    trail_particles = $TrailParticles
    animation_player = $AnimationPlayer
    audio_player = $AudioStreamPlayer2D
    
    # 设置默认状态
    set_process(false)
    
    # 如果有激活音效，设置它
    if activation_sound:
        audio_player.stream = activation_sound
    
    # 添加到检查点组
    add_to_group("Checkpoint")

def _on_body_entered(body: Node2D) -> void:
    # 检查是否是玩家
    if body.name == "Player" or body.is_in_group("Player"):
        # 激活检查点
        activate()

def activate() -> void:
    # 防止重复激活
    if is_activated:
        return
    
    is_activated = true
    is_active = true
    
    # 播放激活动画
    animation_player.play("activate")
    
    # 发射激活粒子
    activation_particles.emitting = true
    
    # 播放激活音效
    if audio_player.stream and not audio_player.playing:
        audio_player.play()
    
    # 改变视觉效果
    update_visual_state()
    
    # 等待激活动画完成
    await animation_player.animation_finished
    
    # 开始活跃状态的浮动动画
    animation_player.play("active")
    
    # 开始发光粒子
    glow_particles.emitting = true
    
    # 发出检查点到达信号
    emit_signal("reached", self)
    
    # 开始处理更新
    set_process(true)

def reset_state() -> void:
    # 重置检查点状态
    is_active = false
    is_activated = false
    
    # 停止所有动画和粒子
    animation_player.stop()
    glow_particles.emitting = false
    activation_particles.emitting = false
    trail_particles.emitting = false
    
    # 恢复原始视觉状态
    update_visual_state()
    
    # 停止处理更新
    set_process(false)

def update_visual_state() -> void:
    # 根据激活状态更新视觉效果
    if is_activated:
        # 激活状态 - 紫色调
        sprite.modulate = Color(1.0, 0.6, 1.0, 1.0)
        glow_particles.color = Color(1.0, 0.6, 1.0, 1.0)
        glow_particles.emitting = true
    else:
        # 未激活状态 - 蓝色调
        sprite.modulate = Color(0.6, 0.8, 1.0, 1.0)
        glow_particles.color = Color(0.6, 0.8, 1.0, 1.0)
        glow_particles.emitting = true  # 即使未激活也保持发光效果

def _process(delta: float) -> void:
    # 仅在激活状态下处理
    if is_active and is_activated:
        # 这里可以添加持续的视觉效果或逻辑
        pass

def _physics_process(delta: float) -> void:
    # 检查玩家是否在范围内
    var player = get_player_in_range()
    if player and not is_activated:
        # 显示互动提示或视觉反馈
        pulse_effect()

def get_player_in_range() -> Node2D:
    # 检查范围内的玩家
    var bodies = get_overlapping_bodies()
    for body in bodies:
        if body.name == "Player" or body.is_in_group("Player"):
            return body
    return null

def pulse_effect() -> void:
    # 为未激活的检查点添加脉冲效果，吸引玩家注意
    if not is_activated and not animation_player.is_playing():
        # 可以添加一个简单的脉冲动画
        var tween = create_tween()
        tween.tween_property(sprite, "scale", Vector2(1.2, 1.2), 0.5)
        tween.tween_property(sprite, "scale", Vector2(1.0, 1.0), 0.5)

def set_glow_intensity(intensity: float) -> void:
    # 设置发光强度
    glow_intensity = clamp(intensity, 0.1, 3.0)
    # 更新粒子效果的强度
    glow_particles.amount = int(100 * glow_intensity)
    glow_particles.speed = 20.0 * glow_intensity

def _draw() -> void:
    # 可选择在调试模式下绘制激活范围
    if Engine.is_editor_hint() or OS.get_cmdline_args().has("debug"):
        draw_circle(Vector2(0, 0), activation_radius, Color(0.8, 0.2, 0.2, 0.2))
        draw_circle(Vector2(0, 0), activation_radius, Color(0.8, 0.2, 0.2, 0.5), 1)

def get_save_data() -> Dictionary:
    # 获取检查点的保存数据
    return {
        "position": position,
        "is_activated": is_activated
    }

def load_save_data(data: Dictionary) -> void:
    # 加载检查点的保存数据
    if data.has("is_activated") and data["is_activated"]:
        activate()
