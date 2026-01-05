extends Node2D

# 关卡类型枚举
enum LevelType {
    COLLECT,
    SURVIVAL,
    TIME_TRIAL,
    EXPLORATION,
    COMBAT
}

# 关卡配置
@export var level_name = "教学关卡"
@export var level_id = "level_1"
@export var level_type = LevelType.COLLECT
@export var difficulty = "normal"  # easy, normal, hard, expert
@export var next_level = ""
@export var target_score = 0
@export var time_limit = 0  # 0表示没有时间限制
@export var required_echoes = 0  # 收集类型关卡需要的回声数量
@export var target_enemies = 0  # 战斗类型关卡需要击败的敌人数量
@export var survival_time = 0  # 生存类型关卡需要生存的时间
@export var secret_locations = 0  # 隐藏位置数量（用于探索类关卡）
@export var available_checkpoints = 3  # 可用检查点数量

# 关卡状态
var current_checkpoints = 0
var player_reached_checkpoints = []
var level_start_time = 0.0
var elapsed_time = 0.0
var player_deaths_in_level = 0
var secrets_discovered = 0
var enemies_defeated = 0
var echoes_collected = 0
var level_completed = false
var level_score = 0
var level_grade = ""
var best_time = INF

# 引用
var game_manager = null
var player = null
var checkpoints = []
var exit_area = null

# 缓存引用
var pause_menu_scene = preload("res://scenes/ui/PauseMenu.tscn")
var player_scene = preload("res://scenes/Player.tscn")
var tree_ref = null

# 常量定义
const MAX_LEVEL_SCORE = 2000
const DEFAULT_START_POSITION = Vector2(100, 100)
const FADE_DURATION = 1.0
const COMPLETION_DELAY = 3.0
const RESPAWN_DELAY = 1.0

func _ready():
    tree_ref = get_tree()
    
    # 初始化引用
    game_manager = GameManager
    
    if game_manager:
        game_manager.current_level = level_name
        game_manager.start_speed_run()
    
    # 初始化玩家引用
    player = _get_player()
    
    # 等待一帧，确保所有子节点已加入组后再检索
    await tree_ref.process_frame
    # 寻找所有检查点和出口区域
    _find_level_boundaries()
    
    # 初始化关卡状态
    _initialize_level_state()
    
    # 注册关卡开始时间
    level_start_time = Time.get_ticks_msec() / 1000.0
    
    # 设置关卡难度
    _apply_difficulty_settings()
    
    # 实例化并添加暂停菜单
    var pause_menu = pause_menu_scene.instantiate()
    add_child(pause_menu)
    
    # 初始化输入映射
    if not InputMap.has_action("pause"):
        InputMap.add_action("pause")
        var event = InputEventKey.new()
        event.keycode = KEY_ESCAPE
        InputMap.action_add_event("pause", event)

func _process(delta):
    if level_completed:
        return
    
    elapsed_time += delta
    
    if game_manager and game_manager.has_method("update_level_timer"):
        game_manager.update_level_timer(elapsed_time)
    
    _check_level_completion_conditions()
    
    if level_type == LevelType.SURVIVAL and survival_time > 0:
        var remaining_time = survival_time - elapsed_time
        if remaining_time <= 0:
            _activate_exit()
        elif game_manager and game_manager.has_method("update_survival_timer"):
            game_manager.update_survival_timer(remaining_time)

func _on_exit_area_body_entered(body):
    if body.name == "Player" or body.is_in_group("Player"):
        _complete_level(body)

func _complete_level(player):
    if level_completed:
        return
    
    level_completed = true
    
    _calculate_level_score()
    _evaluate_level_grade()
    _play_sound_effect("completion")
    
    set_process(false)
    
    if elapsed_time < best_time:
        best_time = elapsed_time
    
    if game_manager:
        game_manager.add_score(level_score)
        game_manager.unlock_achievement("complete_level")
        game_manager.update_achievement_progress("door_opener", 1)
        
        if player_deaths_in_level == 0 and level_id == "level_1":
            game_manager.unlock_achievement("no_deaths")
        
        game_manager.save_player_data()
        game_manager.emit_signal("level_completed", level_id, level_score, elapsed_time)
        
        _show_completion_ui()
        
        await tree_ref.create_timer(COMPLETION_DELAY).timeout
        
        if next_level:
            _load_next_level()
        else:
            _show_game_victory()
    else:
        await tree_ref.create_timer(2.0).timeout
        tree_ref.reload_current_scene()

func _spawn_player(spawn_position = Vector2.ZERO):
    if not player_scene:
        push_error("Player scene is not preloaded.")
        return null

    player = _get_player()
    if player:
        player.position = spawn_position if spawn_position != Vector2.ZERO else _get_start_position()
        player.reset_state()
        return player
    
    player = player_scene.instantiate()
    player.position = spawn_position if spawn_position != Vector2.ZERO else _get_start_position()
    add_child(player)
    
    if player.has_signal("player_died"):
        if not player.is_connected("player_died", Callable(self, "_on_player_died")):
            player.connect("player_died", Callable(self, "_on_player_died"))
    if player.has_signal("echo_collected"):
        if not player.is_connected("echo_collected", Callable(self, "_on_echo_collected")):
            player.connect("echo_collected", Callable(self, "_on_echo_collected"))
    
    return player
    
func _get_start_position():
    if player_reached_checkpoints.size() > 0:
        return player_reached_checkpoints.back().position
    
    var start_point = get_node_or_null("StartPoint")
    if start_point:
        return start_point.position
    
    return DEFAULT_START_POSITION

func _reset_level():
    player_deaths_in_level = 0
    _reset_interactive_objects()
    _reset_checkpoints()
    
    if player:
        player.reset_state()
        player.position = _get_start_position()
    else:
        _spawn_player()
        
func _reset_interactive_objects():
    for door in tree_ref.get_nodes_in_group("Door"):
        if door.has_method("reset_state"):
            door.reset_state()
    
    for collectible in tree_ref.get_nodes_in_group("Collectible"):
        if collectible.has_method("reset_state"):
            collectible.reset_state()

func _reset_checkpoints():
    # 重置所有检查点状态
    for checkpoint in tree_ref.get_nodes_in_group("Checkpoint"):
        if checkpoint.has_method("reset_state"):
            checkpoint.reset_state()
        if checkpoint.has_method("clear_reached"):
            checkpoint.clear_reached()
    # 清空本关记录的已达成检查点列表
    player_reached_checkpoints.clear()

func _get_player():
    var player_node = find_child("Player", true, false)
    if not player_node:
        for child in get_children():
            if child.is_in_group("Player"):
                player_node = child
                break
    return player_node
    
func _find_level_boundaries():
    checkpoints = []
    # 优先通过组检索检查点
    for checkpoint in tree_ref.get_nodes_in_group("Checkpoint"):
        checkpoints.append(checkpoint)
        if not checkpoint.is_connected("checkpoint_reached", Callable(self, "_on_checkpoint_reached")):
            checkpoint.connect("checkpoint_reached", Callable(self, "_on_checkpoint_reached"))
    # 如果未找到，后备：根据名称容器检索
    if checkpoints.size() == 0:
        var cps_container = find_child("Checkpoints", true, false)
        if cps_container:
            for child in cps_container.get_children():
                checkpoints.append(child)
                if child.has_signal("checkpoint_reached") and not child.is_connected("checkpoint_reached", Callable(self, "_on_checkpoint_reached")):
                    child.connect("checkpoint_reached", Callable(self, "_on_checkpoint_reached"))
    print("Found %d checkpoints" % checkpoints.size())

    exit_area = find_child("ExitArea", true, false)
    if not exit_area:
        for child in get_children():
            if child.is_in_group("Exit"):
                exit_area = child
                break
    
    if exit_area and not exit_area.is_connected("body_entered", Callable(self, "_on_exit_area_body_entered")):
        exit_area.connect("body_entered", Callable(self, "_on_exit_area_body_entered"))

func _initialize_level_state():
    player_reached_checkpoints = []
    player_deaths_in_level = 0
    secrets_discovered = 0
    enemies_defeated = 0
    echoes_collected = 0
    level_completed = false
    level_score = 0
    level_grade = ""
    elapsed_time = 0.0
    _load_level_data()
    
func _apply_difficulty_settings():
    if not game_manager:
        return

    var health_values = {
        "easy": 5,
        "normal": 3,
        "hard": 2,
        "expert": 1
    }

    var health = health_values.get(difficulty, 3)
    game_manager.player_data.max_health = health
    game_manager.player_data.health = health
    
func _check_level_completion_conditions():
    match level_type:
        LevelType.COLLECT:
            if required_echoes > 0 and echoes_collected >= required_echoes:
                _activate_exit()
        LevelType.COMBAT:
            if target_enemies > 0 and enemies_defeated >= target_enemies:
                _activate_exit()
        LevelType.SURVIVAL:
            if survival_time > 0 and elapsed_time >= survival_time:
                _activate_exit()
    
func _activate_exit():
    if exit_area:
        exit_area.visible = true
        if exit_area.has_method("activate"):
            exit_area.activate()
    
func _on_player_died():
    player_deaths_in_level += 1
    await tree_ref.create_timer(RESPAWN_DELAY).timeout
    _respawn_player()

func _respawn_player():
    if player:
        player.position = _get_start_position()
        player.reset_state()

func _on_echo_collected(amount):
    echoes_collected += amount
    
func _on_enemy_defeated():
    enemies_defeated += 1
    
func _on_checkpoint_reached(checkpoint):
    if not checkpoint in player_reached_checkpoints:
        player_reached_checkpoints.append(checkpoint)
        current_checkpoints += 1
        if game_manager:
            game_manager.player_data.last_checkpoint = checkpoint.position
            game_manager.save_player_data()
        _play_sound_effect("checkpoint")
    
func _calculate_level_score():
    level_score = 0
    level_score += _calculate_time_bonus()
    level_score += _calculate_completion_bonus()
    level_score += _calculate_penalty()
    level_score = max(0, min(level_score, MAX_LEVEL_SCORE))

func _calculate_time_bonus():
    if time_limit > 0:
        return max(0, time_limit - elapsed_time) * 10
    return 0

func _calculate_completion_bonus():
    var bonus = 0
    if level_type == LevelType.COLLECT:
        bonus += echoes_collected * 50
    if level_type == LevelType.COMBAT:
        bonus += enemies_defeated * 100
    bonus += secrets_discovered * 200
    
    var difficulty_multiplier = {
        "hard": 1.2,
        "expert": 1.5
    }.get(difficulty, 1.0)
    
    return bonus * difficulty_multiplier

func _calculate_penalty():
    return player_deaths_in_level * -150

    
func _evaluate_level_grade():
    var grade_map = [
        {"threshold": 0.9, "grade": "S"},
        {"threshold": 0.75, "grade": "A"},
        {"threshold": 0.6, "grade": "B"},
        {"threshold": 0.4, "grade": "C"},
    ]

    var percentage = level_score / float(MAX_LEVEL_SCORE)
    for entry in grade_map:
        if percentage >= entry.threshold:
            level_grade = entry.grade
            return

    level_grade = "D"
    
func _show_completion_ui():
    if game_manager and game_manager.has_method("show_level_completion"):
        game_manager.show_level_completion(level_score, level_grade, elapsed_time, player_deaths_in_level)
    else:
        print("Level Complete!")
        print("Score: %d" % level_score)
        print("Grade: %s" % level_grade)
        print("Time: %d seconds" % int(elapsed_time))
    
func _load_next_level():
    if game_manager and next_level:
        game_manager.load_level(next_level)

func _show_game_victory():
    if game_manager and game_manager.has_method("show_victory_screen"):
        game_manager.show_victory_screen()
    else:
        print("Congratulations! You have completed the game.")
        if game_manager:
            game_manager.unlock_achievement("victory_master")

func _fade_to_black():
    _fade_screen(Color(0, 0, 0, 1), FADE_DURATION)

func _fade_from_black():
    _fade_screen(Color(0, 0, 0, 0), FADE_DURATION)

func _fade_screen(color, duration):
    if game_manager and game_manager.has_method("fade_screen"):
        game_manager.fade_screen(color, duration)

func _play_sound_effect(sound_name):
    if not game_manager or not game_manager.has_method("play_sound"):
        return
    
    game_manager.play_sound(sound_name)
    
func _load_level_data():
    if game_manager:
        var data = game_manager.get_level_data(level_id)
        if data:
            best_time = data.get("best_time", INF)

func _save_level_data():
    if game_manager:
        var data = {
            "best_time": best_time
        }
        game_manager.save_level_data(level_id, data)
    
func get_level_statistics():
    return {
        "level_name": level_name,
        "level_id": level_id,
        "elapsed_time": elapsed_time,
        "player_deaths": player_deaths_in_level,
        "secrets_found": secrets_discovered,
        "enemies_defeated": enemies_defeated,
        "echoes_collected": echoes_collected,
        "score": level_score,
        "grade": level_grade
    }
    
func register_secret_discovered():
    secrets_discovered += 1
    if game_manager:
        game_manager.add_score(150)
    if secrets_discovered >= secret_locations and secret_locations > 0:
        if game_manager:
            game_manager.add_echoes(3)
            game_manager.add_score(500)
