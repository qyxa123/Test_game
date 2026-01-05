extends Area2D

# 门的配置变量
@export var required_echo = 5  # 需要的回声数量
@export var destination_scene = ""  # 目标场景路径
@export var door_color = Color(0.3, 0.6, 1, 1)  # 门的颜色

# 状态变量
var is_open = false
var interacting_player = null
var is_locked = true

# 引用
var game_manager = null
var animation_player: AnimationPlayer = null
var audio_player: AudioStreamPlayer2D = null
var glow_particles: GPUParticles2D = null
var interact_particles: GPUParticles2D = null
var interact_hint: Control = null
var label: Label = null

func _ready():
    # 获取节点引用
    game_manager = GameManager
    animation_player = $AnimationPlayer if has_node("AnimationPlayer") else null
    audio_player = $AudioStreamPlayer2D if has_node("AudioStreamPlayer2D") else null
    glow_particles = $GlowParticles if has_node("GlowParticles") else null
    interact_particles = $InteractParticles if has_node("InteractParticles") else null
    interact_hint = $InteractHint if has_node("InteractHint") else null
    label = $InteractHint/Label if has_node("InteractHint/Label") else null
    
    # 设置门的视觉效果
    setup_visuals()
    
    # 更新交互提示
    update_interact_hint()
    
    # 启动闲置动画
    if animation_player and animation_player.has_animation("idle"):
        animation_player.play("idle")
    
    # 设置碰撞层和掩码
    set_collision_layer_value(1, true)  # 世界层
    set_collision_mask_value(2, true)   # 玩家层

func setup_visuals():
    # 设置门的视觉效果
    # 设置精灵颜色
    var sprite = $Sprite2D if has_node("Sprite2D") else null
    if sprite:
        sprite.modulate = door_color
    
    # 设置发光粒子颜色
    if glow_particles:
        var material = glow_particles.process_material as ParticleProcessMaterial
        if material:
            material.color = door_color
            material.color.a = 0.8
    
    # 设置交互粒子颜色
    if interact_particles:
        var material = interact_particles.process_material as ParticleProcessMaterial
        if material:
            material.color = Color(door_color.r * 1.2, door_color.g * 1.2, door_color.b, 0.9)

func update_interact_hint():
    # 更新交互提示文本
    if label:
        if is_locked:
            label.text = "按E交互 (需要" + str(required_echo) + "个能量)"
        else:
            label.text = "按E交互"

func _on_body_entered(body):
    # 检查是否是玩家
    if body.name == "Player" and body.is_in_group("player") and not is_open:
        interacting_player = body
        show_interact_hint()
        
        # 如果玩家可以打开门，改变提示颜色
        if can_player_open_door():
            if label:
                label.add_theme_color_override("font_color", Color(0.5, 1, 0.5, 1))

func _on_body_exited(body):
    # 玩家离开交互区域
    if body == interacting_player:
        interacting_player = null
        hide_interact_hint()

func show_interact_hint():
    # 显示交互提示
    if interact_hint:
        interact_hint.visible = true

func hide_interact_hint():
    # 隐藏交互提示
    if interact_hint:
        interact_hint.visible = false

func can_player_open_door():
    # 检查玩家是否有足够的回声开门
    return game_manager and game_manager.get_echoes() >= required_echo

func interact(player):
    # 检查是否可以交互
    if not can_interact(player):
        return false
    
    # 播放交互粒子效果
    if interact_particles:
        interact_particles.emitting = true
    
    # 播放交互动画
    if animation_player and animation_player.has_animation("interact"):
        animation_player.play("interact")
    
    # 播放交互音效
    if audio_player:
        audio_player.play()
    
    # 检查玩家是否满足开门条件
    if is_locked and can_player_open_door():
        # 消耗回声
        game_manager.add_echoes(-required_echo)
        game_manager.update_hud()
        
        # 更新成就进度
        if game_manager.has_method("update_achievement_progress"):
            game_manager.update_achievement_progress("door_opener", 1)
        
        # 打开门
        open_door()
        
        # 返回成功
        return true
    elif not is_locked:
        # 门已解锁，可以直接通过
        open_door()
        return true
    
    return false

func open_door():
    # 设置门为打开状态
    is_open = true
    is_locked = false
    
    # 播放开门动画
    if animation_player and animation_player.has_animation("open"):
        animation_player.play("open")
    
    # 禁用碰撞
    var door_collider = $DoorCollider if has_node("DoorCollider") else null
    if door_collider:
        door_collider.disabled = true
    
    # 停止发光粒子
    if glow_particles:
        glow_particles.emitting = false
    
    # 隐藏交互提示
    hide_interact_hint()
    
    # 处理场景切换
    if destination_scene:
        # 延迟场景切换，等待动画播放完成
        yield(animation_player, "animation_finished")
        yield(get_tree().create_timer(0.5), "timeout")
        if ResourceLoader.exists(destination_scene):
            get_tree().change_scene_to_file(destination_scene)
        else:
            push_error("Door: destination scene missing -> " + destination_scene)

func can_interact(player):
    # 检查是否可以与玩家交互
    return interacting_player == player and not is_open

# 处理动画完成信号
func _on_animation_player_animation_finished(animation_name):
    if animation_name == "interact" and not is_open:
        # 交互动画完成后，如果门未打开，恢复到idle状态
        if animation_player and animation_player.has_animation("idle"):
            animation_player.play("idle")
    elif animation_name == "open":
        # 开门动画完成后的逻辑：确保交互提示隐藏并尝试场景跳转
        hide_interact_hint()
        if destination_scene and ResourceLoader.exists(destination_scene):
            get_tree().change_scene_to_file(destination_scene)
