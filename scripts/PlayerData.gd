extends Resource
class_name PlayerData

# Player stats
@export var health: int = 3
@export var max_health: int = 3
@export var score: int = 0
@export var coins: int = 0
@export var level: int = 1
@export var experience: int = 0
@export var echoes: int = 0

# Player progress
@export var deaths: int = 0
@export var distance_traveled: float = 0.0
@export var total_play_time: float = 0.0
@export var survival_remaining_time: float = 0.0
@export var doors_opened: int = 0
@export var items_collected: int = 0

# Current level and checkpoint
@export var current_level_index: int = 0
@export var last_checkpoint: Vector2 = Vector2.ZERO

# 扩展字段（与 GameManager 最小实现配合）
@export var unlocked_skills: Array = []
@export var is_invincible: bool = false
@export var coins_multiplier: int = 1
