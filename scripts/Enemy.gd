extends CharacterBody2D

# 敌人属性
var health = 2
var damage = 1
var speed = 50
var detection_range = 150
var attack_range = 30
var attack_cooldown = 1.0
var attack_timer = 0

# 状态变量
var is_alive = true
var is_aggro = false
var is_attacking = false
var facing_right = false

# 引用
var player = null

func _ready():
    # 寻找玩家引用
    player = get_tree().get_first_node_in_group("player")
    if not player:
        # 如果没有找到，尝试在_process中查找，同时记录提示
        push_warning("Enemy: player not found in group 'player', will retry in _physics_process.")
    
    # 设置随机初始朝向
    facing_right = randf() > 0.5
    if not facing_right:
        scale.x = -1

func _physics_process(delta):
    if not is_alive:
        return
    
    # 如果还没有找到玩家，继续查找
    if not player:
        player = get_tree().get_first_node_in_group("player")
        return
    
    # 更新攻击计时器
    if attack_timer > 0:
        attack_timer -= delta
    
    # 检测玩家
    if is_in_detection_range():
        is_aggro = true
        chase_player(delta)
        if is_in_attack_range() and attack_timer <= 0:
            attack()
    else:
        is_aggro = false
        patrol(delta)
    
    # 应用重力（如果有需要）
    velocity.y += 1200 * delta
    
    # 移动敌人
    move_and_slide()

func is_in_detection_range():
    if not player:
        return false
    
    var distance = global_position.distance_to(player.global_position)
    return distance <= detection_range

func is_in_attack_range():
    if not player:
        return false
    
    var distance = global_position.distance_to(player.global_position)
    return distance <= attack_range

func chase_player(delta):
    if not player:
        return
    
    # 计算方向
    var direction = player.global_position.x - global_position.x
    
    # 更新朝向
    if direction > 0 and not facing_right:
        flip()
    elif direction < 0 and facing_right:
        flip()
    
    # 移动向玩家
    velocity.x = sign(direction) * speed

func patrol(delta):
    # 简单的巡逻行为
    velocity.x = speed if facing_right else -speed
    
    # 这里可以添加墙壁检测和转身逻辑
    # 暂时省略，实际项目中需要实现

func attack():
    if not player:
        return
    
    is_attacking = true
    attack_timer = attack_cooldown
    
    # 对玩家造成伤害
    player.take_damage(damage)
    
    # 添加攻击反馈
    GameManager.screen_shake(0.3, 0.1)
    
    # 这里可以添加攻击动画和特效
    yield(get_tree().create_timer(0.2), "timeout")
    is_attacking = false

func take_damage(amount):
    health -= amount
    
    # 添加受伤反馈
    GameManager.screen_shake(0.2, 0.05)
    
    # 受伤闪烁效果
    var tween = Tween.new()
    add_child(tween)
    
    # 这里可以添加更多的受伤效果
    
    if health <= 0:
        die()

func die():
    is_alive = false
    
    # 通知GameManager增加分数和经验
    if GameManager:
        GameManager.add_score(100)
        GameManager.add_experience(20)
        GameManager.unlock_achievement("first_kill")
    
    # 播放死亡动画和音效
    # 这里可以添加死亡动画
    
    # 移除敌人
    yield(get_tree().create_timer(0.5), "timeout")
    queue_free()

func flip():
    facing_right = not facing_right
    scale.x = -scale.x

func on_wall_collision():
    # 墙壁碰撞处理
    flip()
    velocity.x = 0

func _on_VisibilityNotifier2D_screen_exited():
    # 当敌人离开屏幕时可能的处理
    queue_free()
