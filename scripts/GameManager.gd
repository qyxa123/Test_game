extends Node

const ProjectilePool = preload("res://scripts/ProjectilePool.gd")
const PlayerData = preload("res://scripts/PlayerData.gd")

# 状态
var player_data: PlayerData = PlayerData.new()
var shop_manager: Node = null
var current_level: String = ""
var _double_coins_timer: Timer
var _invincibility_timer: Timer
var _speed_run_start_time: float = 0.0

# 信号（与 UIManager 一致）
signal player_health_changed(new_health)
signal score_updated(new_score)
signal coins_updated(new_coins)
signal game_paused
signal game_resumed
signal level_completed(level_id, level_score, elapsed_time)

var projectile_pool

func _ready():
    # 初始化弹幕池并指定弹幕场景
    projectile_pool = ProjectilePool.new()
    var projectile_scene_path := "res://scenes/Projectile.tscn"
    if ResourceLoader.exists(projectile_scene_path):
        projectile_pool.projectile_scene = ResourceLoader.load(projectile_scene_path)
    else:
        push_warning("GameManager: projectile scene missing -> " + projectile_scene_path)
    add_child(projectile_pool)

    # 防御式加载商店 UI
    if ResourceLoader.exists("res://scenes/ui/Shop.tscn"):
        var shop_packed: PackedScene = ResourceLoader.load("res://scenes/ui/Shop.tscn")
        if shop_packed:
            var shop_scene = shop_packed.instantiate()
            add_child(shop_scene)
            shop_manager = shop_scene
            shop_manager.hide()

    # 初始化计时器
    _double_coins_timer = Timer.new()
    _invincibility_timer = Timer.new()
    _double_coins_timer.one_shot = true
    _invincibility_timer.one_shot = true
    add_child(_double_coins_timer)
    add_child(_invincibility_timer)
    _double_coins_timer.timeout.connect(_on_double_coins_timeout)
    _invincibility_timer.timeout.connect(_on_invincibility_timeout)

func get_projectile_pool():
    return projectile_pool



# --- 核心 API ---
func update_player_health(new_health: int) -> void:
    player_data.health = clamp(new_health, 0, player_data.max_health)
    emit_signal("player_health_changed", player_data.health)
    if player_data.health <= 0:
        _on_player_death()

func add_score(amount: int) -> void:
    player_data.score += amount
    emit_signal("score_updated", player_data.score)

func add_coins(amount: int) -> void:
    var actual = amount * player_data.coins_multiplier
    player_data.coins += actual
    emit_signal("coins_updated", player_data.coins)

func add_echoes(amount: int) -> void:
    player_data.echoes += amount
    if player_data.echoes < 0:
        player_data.echoes = 0
    # HUD 更新可在此统一触发
    update_hud()

func get_echoes() -> int:
    return player_data.echoes

func add_experience(amount: int) -> void:
    player_data.experience += amount

func unlock_achievement(name: String) -> void:
    # 最小实现：打印或记录，可扩展为真正的成就系统
    push_warning("Achievement unlocked: %s" % name)

func update_achievement_progress(id: String, step: int) -> void:
    # 最小实现：打印或记录
    push_warning("Achievement progress %s += %d" % [id, step])

func update_hud() -> void:
    # 最小实现：重新发射常用信号即可
    emit_signal("coins_updated", player_data.coins)
    emit_signal("score_updated", player_data.score)
    emit_signal("player_health_changed", player_data.health)

# --- 游戏流程控制 ---
func start_game() -> void:
    # 最小实现：加载第一关（若存在）
    var level_path = "res://scenes/Level1.tscn"
    if ResourceLoader.exists(level_path):
        load_level(level_path)
    else:
        push_error("Missing level: %s" % level_path)

func resume_game() -> void:
    get_tree().paused = false
    emit_signal("game_resumed")

func pause_game() -> void:
    get_tree().paused = true
    emit_signal("game_paused")

func start_new_game() -> void:
    # 重置基本数据并加载第一关
    player_data.health = player_data.max_health
    player_data.score = 0
    player_data.coins = 0
    player_data.experience = 0
    player_data.echoes = 0
    start_game()

func load_game() -> void:
    # 占位：未来从存档恢复关卡
    push_warning("load_game placeholder executed")
    start_game()

func load_level(path: String) -> void:
    if path and ResourceLoader.exists(path):
        current_level = path
        get_tree().change_scene_to_file(path)
    else:
        push_error("Invalid level path: %s" % path)

func start_speed_run() -> void:
    _speed_run_start_time = Time.get_ticks_msec() / 1000.0

func update_level_timer(elapsed_time: float) -> void:
    # 可扩展：记录到 player_data / 统计
    player_data.total_play_time = elapsed_time

func update_survival_timer(remaining_time: float) -> void:
    # 最小实现：记录剩余时间，供 UI 显示或逻辑使用
    player_data.survival_remaining_time = max(remaining_time, 0.0)

# UI/音频/视觉占位
func play_sound(name: String) -> void:
    push_warning("play_sound placeholder: %s" % name)

func fade_screen(color: Color, duration: float) -> void:
    push_warning("fade_screen placeholder: %s for %f" % [color, duration])

func show_level_completion(score: int, grade: String, elapsed_time: float, deaths: int) -> void:
    push_warning("Level complete: score=%d grade=%s time=%.2f deaths=%d" % [score, grade, elapsed_time, deaths])

func show_victory_screen() -> void:
    push_warning("Victory screen placeholder")

func get_level_data(level_id: String) -> Dictionary:
    # 占位：返回空数据以避免报错
    return {}

# 保存/加载（简版）
func save_player_data(path: String = "user://savegame.json") -> void:
    var d = {
        "health": player_data.health,
        "max_health": player_data.max_health,
        "score": player_data.score,
        "coins": player_data.coins,
        "experience": player_data.experience,
        "echoes": player_data.echoes,
        "unlocked_skills": player_data.unlocked_skills
    }
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(d))
        file.close()

func load_player_data(path: String = "user://savegame.json") -> void:
    if not FileAccess.file_exists(path):
        return
    var file := FileAccess.open(path, FileAccess.READ)
    if file:
        var txt = file.get_as_text()
        file.close()
        var result = JSON.parse_string(txt)
        if typeof(result) == TYPE_DICTIONARY:
            var d: Dictionary = result
            player_data.health = int(d.get("health", player_data.health))
            player_data.max_health = int(d.get("max_health", player_data.max_health))
            player_data.score = int(d.get("score", player_data.score))
            player_data.coins = int(d.get("coins", player_data.coins))
            player_data.experience = int(d.get("experience", player_data.experience))
            player_data.echoes = int(d.get("echoes", player_data.echoes))
            player_data.unlocked_skills = d.get("unlocked_skills", [])

# 商店
func open_shop():
    if shop_manager:
        shop_manager.show()
        get_tree().paused = true

func close_shop():
    if shop_manager:
        shop_manager.hide()
        get_tree().paused = false

# 技能/状态
func is_skill_unlocked(skill_name: String) -> bool:
    return skill_name in player_data.unlocked_skills

func start_double_coins(duration: float) -> void:
    player_data.coins_multiplier = 2
    _double_coins_timer.start(duration)

func _on_double_coins_timeout() -> void:
    player_data.coins_multiplier = 1

func start_invincibility(duration: float) -> void:
    player_data.is_invincible = true
    _invincibility_timer.start(duration)

func _on_invincibility_timeout() -> void:
    player_data.is_invincible = false

func _on_player_death() -> void:
    # 简单处理：重载当前场景
    get_tree().reload_current_scene()
