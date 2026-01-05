extends Area2D

# 生命恢复拾取物脚本

@export var health_amount = 25

func _on_body_entered(body):
    if body.is_in_group("player"):
        GameManager.update_player_health(GameManager.player_data.health + health_amount)
        queue_free()
