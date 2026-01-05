extends Area2D

# 双倍金币拾取物脚本

@export var duration = 10.0 # seconds

func _on_body_entered(body):
    if body.is_in_group("player"):
        GameManager.start_double_coins(duration)
        queue_free()
