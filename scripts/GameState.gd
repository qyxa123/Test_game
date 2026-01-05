extends Node

# 全局游戏状态（可在各系统中读取/更新）
var score: int = 0
var lives: int = 3
var echoes_enabled: bool = true

# 将来可放入解锁状态、设置等
var unlocked_skills := {
    "double_jump": false,
    "dash": false,
}

func is_skill_unlocked(name: String) -> bool:
    return unlocked_skills.get(name, false)

func unlock_skill(name: String):
    unlocked_skills[name] = true

func add_score(amount: int):
    score += amount

