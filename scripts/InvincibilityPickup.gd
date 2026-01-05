extends Area2D

# 无敌拾取物脚本

@export var duration = 5.0 # seconds

func _on_body_entered(body):
    if body.is_in_group("player"):
        GameManager.start_invincibility(duration)
        queue_free()
