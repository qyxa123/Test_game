extends CharacterBody2D

@export var speed := 200.0
@export var jump_force := -500.0
@export var gravity := 1200.0
@export var acceleration := 3000.0

# Double Jump
var can_double_jump = false

# Dash
@export var dash_speed := 500.0
@export var dash_duration := 0.2
var is_dashing = false
var dash_direction: Vector2 = Vector2.ZERO

# Skill cache
var has_double_jump := false
var has_dash := false


var dash_timer: Timer

# Echo snapshot buffer (for rewind/visual echo)
var echo_buffer: Array = []
const ECHO_MAX := 60  # 60 frames

func _ready():
    # 确保加入玩家组，便于其他系统检索
    add_to_group("Player")
    # Ensure dash timer exists and is connected (without $ lookup errors)
    if has_node("DashTimer"):
        dash_timer = get_node("DashTimer")
    else:
        dash_timer = Timer.new()
        dash_timer.name = "DashTimer"
        dash_timer.one_shot = true
        add_child(dash_timer)
    dash_timer.one_shot = true
    if not dash_timer.timeout.is_connected(_on_DashTimer_timeout):
        dash_timer.timeout.connect(_on_DashTimer_timeout)

    # Initialize skill cache safely
    if GameManager and GameManager.has_method("is_skill_unlocked"):
        has_double_jump = GameManager.is_skill_unlocked("double_jump")
        has_dash = GameManager.is_skill_unlocked("dash")
    else:
        has_double_jump = false
        has_dash = false
    # 确保基本输入映射存在（兼容未配置的项目）
    _ensure_default_input_actions()

func _physics_process(delta):
    # Dash
    if is_dashing:
        velocity = dash_direction * dash_speed
        move_and_slide()
        return

    # 处理输入（只在按键按下时触发）
    _handle_input()

    if Input.is_action_just_pressed("dash") and has_dash:
        is_dashing = true
        var dx = Input.get_axis("move_left", "move_right")
        var dy = Input.get_axis("ui_up", "ui_down")
        if dx == 0.0 and dy == 0.0:
            dx = Input.get_axis("ui_left", "ui_right")
            dy = Input.get_axis("ui_up", "ui_down")
        dash_direction = Vector2(dx, dy).normalized()
        velocity = dash_direction * dash_speed
        move_and_slide()
        dash_timer.start(dash_duration)
        return

    var input_x = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
    if input_x == 0.0:
        # 后备：使用 Godot 默认 UI 方向键映射
        input_x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    var target_x = input_x * speed
    velocity.x = lerp(velocity.x, target_x, acceleration * delta)

    # gravity
    velocity.y += gravity * delta

    # jump
    if is_on_floor():
        can_double_jump = true

    if Input.is_action_just_pressed("jump"):
        if is_on_floor():
            velocity.y = jump_force
        elif can_double_jump and has_double_jump:
            velocity.y = jump_force
            can_double_jump = false

    # Godot4: 使用 node 的 velocity 并调用 move_and_slide()
    move_and_slide()

    _record_echo()


func take_damage(amount):
    if GameManager.player_data.is_invincible:
        return
    GameManager.update_player_health(GameManager.player_data.health - amount)

func _on_DashTimer_timeout():
    is_dashing = false

func refresh_skill_cache():
    if GameManager and GameManager.has_method("is_skill_unlocked"):
        has_double_jump = GameManager.is_skill_unlocked("double_jump")
        has_dash = GameManager.is_skill_unlocked("dash")

func _ensure_default_input_actions():
    _ensure_action_with_keys("move_left", [KEY_LEFT, KEY_A])
    _ensure_action_with_keys("move_right", [KEY_RIGHT, KEY_D])
    _ensure_action_with_keys("jump", [KEY_SPACE, KEY_W])
    _ensure_action_with_keys("dash", [KEY_SHIFT, KEY_X])
    _ensure_action_with_keys("interact", [KEY_E, KEY_F])

func _ensure_action_with_keys(action_name: String, keys: Array):
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
        for k in keys:
            var ev = InputEventKey.new()
            ev.keycode = k
            InputMap.action_add_event(action_name, ev)

func _handle_input():
    # 只在按键按下时触发交互，避免每帧都触发
    if Input.is_action_just_pressed("interact"):
        interact()

func interact():
    # 在此实现交互逻辑，例如与 NPC 对话或拾取物品
    print("Interaction triggered by key press")

func reset_state():
    # 重置玩家状态，防止在关卡重置时出现问题
    velocity = Vector2.ZERO
    is_dashing = false
    dash_direction = Vector2.ZERO
    can_double_jump = false
    if dash_timer:
        dash_timer.stop()
    # 重置视觉状态
    if has_node("Sprite2D"):
        get_node("Sprite2D").modulate = Color.WHITE
    # 确保玩家可见
    visible = true
    set_physics_process(true)

func _record_echo():
    # push snapshot, keep size
    var snap = {"pos": global_position, "frame": Time.get_ticks_msec()}
    echo_buffer.append(snap)
    if echo_buffer.size() > ECHO_MAX:
        echo_buffer.pop_front()

func get_echo_snapshots() -> Array:
    return echo_buffer.duplicate()
