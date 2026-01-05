extends Node

signal cutscene_finished

var cutscene_queue = []
var is_playing = false

func play_cutscene(scene_data):
    cutscene_queue.append(scene_data)
    if not is_playing:
        play_next_in_queue()

func play_next_in_queue():
    if cutscene_queue.is_empty():
        is_playing = false
        emit_signal("cutscene_finished")
        return

    is_playing = true
    var scene_data = cutscene_queue.pop_front()

    # Disable player input
    get_tree().get_first_node_in_group("player").set_physics_process(false)

    # Execute cutscene actions
    for action in scene_data:
        match action.type:
            "move":
                var node = get_node(action.node_path)
                var tween = create_tween()
                tween.tween_property(node, "global_position", action.target_position, action.duration)
                await tween.finished
            "dialogue":
                # Assuming a dialogue manager exists
                # DialogueManager.show_dialogue(action.dialogue_id)
                # await DialogueManager.dialogue_finished
                print("Dialogue action skipped: DialogueManager not implemented.")
            "wait":
                await get_tree().create_timer(action.duration).timeout

    # Re-enable player input
    get_tree().get_first_node_in_group("player").set_physics_process(true)

    play_next_in_queue()
