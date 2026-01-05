extends Area2D

# 收集物类型枚举
enum CollectibleType {
    ECHO,
    COIN,
    HEALTH
}

# 配置变量
@export var collectible_type = CollectibleType.ECHO
@export var value = 1  # 根据类型不同，代表不同的数值
@export var respawn_time = 0.0  # 重生时间，0表示不重生
@export var glow_intensity = 1.0  # 发光强度

# 引用
var game_manager = null
var animation_player: AnimationPlayer = null
var audio_player: AudioStreamPlayer2D = null
var glow_particles: GPUParticles2D = null
var collect_particles: GPUParticles2D = null
var sprite: Sprite2D = null

# 状态
var is_respawning = false
var respawn_timer = 0.0
var original_scale = Vector2(0.5, 0.5)

func _ready():
    # 获取节点引用
    game_manager = GameManager
    animation_player = $AnimationPlayer if has_node("AnimationPlayer") else null
    audio_player = $AudioStreamPlayer2D if has_node("AudioStreamPlayer2D") else null
    glow_particles = $GlowParticles if has_node("GlowParticles") else null
    collect_particles = $CollectParticles if has_node("CollectParticles") else null
    sprite = $Sprite2D if has_node("Sprite2D") else null
    
    # 保存原始缩放
    if sprite:
        original_scale = sprite.scale
    
    # 根据收集物类型设置不同的视觉效果
    setup_visuals()
    
    # 启动动画
    if animation_player and animation_player.has_animation("float"):
        animation_player.play("float")
    
    # 设置碰撞层
    set_collision_layer_value(1, true)  # 与玩家碰撞
    set_collision_mask_value(2, true)  # 玩家层

func setup_visuals():
    # 根据收集物类型设置不同的视觉效果
    match collectible_type:
        CollectibleType.ECHO:
            if sprite:
                sprite.modulate = Color(0.8, 0.4, 1, 1)
            if glow_particles:
                var material = glow_particles.process_material as ParticleProcessMaterial
                if material:
                    material.color = Color(0.8, 0.4, 1, 0.8)
        
        CollectibleType.COIN:
            if sprite:
                sprite.modulate = Color(1, 0.9, 0, 1)
            if glow_particles:
                var material = glow_particles.process_material as ParticleProcessMaterial
                if material:
                    material.color = Color(1, 0.9, 0, 0.8)
        
        CollectibleType.HEALTH:
            if sprite:
                sprite.modulate = Color(1, 0.4, 0.4, 1)
            if glow_particles:
                var material = glow_particles.process_material as ParticleProcessMaterial
                if material:
                    material.color = Color(1, 0.4, 0.4, 0.8)

func _process(delta):
    # 处理重生逻辑
    if is_respawning:
        respawn_timer -= delta
        if respawn_timer <= 0.0:
            respawn()

func _on_body_entered(body):
    # 检查是否是玩家
    if body.name == "Player" and not is_respawning:
        collect(body)

func collect(player):
    # 播放收集动画
    if animation_player and animation_player.has_animation("collect"):
        animation_player.play("collect")
    
    # 播放收集粒子效果
    if collect_particles:
        collect_particles.emitting = true
    
    # 停止发光粒子
    if glow_particles:
        glow_particles.emitting = false
    
    # 播放收集音效
    if audio_player:
        audio_player.play()
    
    # 禁用碰撞
    var collision_shape = $CollisionShape2D if has_node("CollisionShape2D") else null
    if collision_shape:
        collision_shape.disabled = true
    
    # 根据类型处理收集逻辑
    match collectible_type:
        CollectibleType.ECHO:
            if game_manager:
                game_manager.add_echoes(value)
                # 更新成就进度
                if game_manager.has_method("update_achievement_progress"):
                    game_manager.update_achievement_progress("echo_collector", value)
        
        CollectibleType.COIN:
            if game_manager:
                game_manager.add_coins(value)
                # 更新成就进度
                if game_manager.has_method("update_achievement_progress"):
                    game_manager.update_achievement_progress("coin_collector", value)
        
        CollectibleType.HEALTH:
            if player.has_method("heal"):
                player.heal(value)
    
    # 延迟处理重生或删除
    await get_tree().create_timer(0.5).timeout
    
    # 处理重生
    if respawn_time > 0.0:
        start_respawn()
    else:
        queue_free()

func start_respawn():
    # 开始重生倒计时
    is_respawning = true
    respawn_timer = respawn_time
    
    # 隐藏收集物元素
    if sprite:
        sprite.hide()
    
    var collision_shape = $CollisionShape2D if has_node("CollisionShape2D") else null
    if collision_shape:
        collision_shape.disabled = true

func respawn():
    # 重生收集物
    is_respawning = false
    
    # 重置并显示收集物
    if sprite:
        sprite.show()
        sprite.scale = original_scale
        sprite.modulate.a = 1.0
    
    # 重新启用碰撞
    var collision_shape = $CollisionShape2D if has_node("CollisionShape2D") else null
    if collision_shape:
        collision_shape.disabled = false
    
    # 重新开始发光粒子
    if glow_particles:
        glow_particles.emitting = true
    
    # 重启动画
    if animation_player and animation_player.has_animation("float"):
        animation_player.play("float")

# 处理动画完成信号（可选，如果需要在动画结束时执行特定操作）
func _on_animation_player_animation_finished(animation_name):
    if animation_name == "collect":
        # 收集动画完成后的逻辑
        # 最小实现：确保收集状态一致
        if glow_particles:
            glow_particles.emitting = false
