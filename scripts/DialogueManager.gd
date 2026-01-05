extends CanvasLayer

signal dialogue_finished

@onready var dialogue_box = $DialogueBox
@onready var text_label = $DialogueBox/TextLabel
@onready var options_container = $DialogueBox/OptionsContainer

var dialogue_data = {}
var current_dialogue_id = null

func _ready():
    dialogue_box.hide()
    # Load dialogue data from a JSON file or other source
    # For example:
    # var file = File.open("res://dialogue.json", File.READ)
    # dialogue_data = JSON.parse(file.get_as_text())
    # file.close()

func show_dialogue(dialogue_id):
    current_dialogue_id = dialogue_id
    dialogue_box.show()
    get_tree().paused = true
    display_dialogue_node(dialogue_id)

func display_dialogue_node(node_id):
    var node_data = dialogue_data[current_dialogue_id][node_id]
    text_label.text = node_data.text

    for child in options_container.get_children():
        child.queue_free()

    if node_data.has("options"):
        for option in node_data.options:
            var button = Button.new()
            button.text = option.text
            button.connect("pressed", self, "_on_option_selected", [option.next_node])
            options_container.add_child(button)
    else:
        var button = Button.new()
        button.text = "Continue"
        button.connect("pressed", self, "_on_dialogue_finished")
        options_container.add_child(button)

func _on_option_selected(next_node):
    if next_node:
        display_dialogue_node(next_node)
    else:
        _on_dialogue_finished()

func _on_dialogue_finished():
    dialogue_box.hide()
    get_tree().paused = false
    emit_signal("dialogue_finished")
