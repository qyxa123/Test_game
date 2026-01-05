extends Area2D
class_name Checkpoint

signal checkpoint_reached(checkpoint_position)

func _ready():
    add_to_group("Checkpoint")

func _on_body_entered(body):
    if body.name == "Player" or body.is_in_group("Player"):
        emit_signal("checkpoint_reached", global_position)
        # Optional: Add visual feedback, like an animation or sound effect
        print("Checkpoint reached at: ", global_position)
