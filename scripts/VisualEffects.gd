extends Node2D

# Dust effect
@export var dust_effect_scene: PackedScene

# Dash trail effect
@export var dash_trail_scene: PackedScene

func create_dust_effect(position: Vector2):
    if dust_effect_scene:
        var dust = dust_effect_scene.instantiate()
        dust.global_position = position
        get_tree().current_scene.add_child(dust)

func create_dash_trail(position: Vector2, direction: float):
    if dash_trail_scene:
        var trail = dash_trail_scene.instantiate()
        trail.global_position = position
        trail.rotation = direction
        get_tree().current_scene.add_child(trail)
