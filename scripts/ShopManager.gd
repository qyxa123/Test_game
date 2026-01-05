extends CanvasLayer

@onready var item_grid = $Panel/ItemGrid

var items = {
    "health_potion": {"name": "Health Potion", "description": "Restores 25 health.", "cost": 50},
    "invincibility": {"name": "Invincibility", "description": "Become invincible for 10 seconds.", "cost": 100}
}

func _ready():
    update_shop()

func update_shop():
    for child in item_grid.get_children():
        child.queue_free()

    for item_id in items:
        var item_data = items[item_id]
        var item_button = Button.new()
        item_button.text = item_data.name + " (" + str(item_data.cost) + ")"
        item_button.pressed.connect(_on_buy_item_pressed.bind(item_id))
        item_grid.add_child(item_button)

func _on_buy_item_pressed(item_id):
    var item_data = items[item_id]
    if GameManager.player_data.coins >= item_data.cost:
        GameManager.add_coins(-item_data.cost)
        # Add item to player's inventory or apply effect
        print("Player bought: ", item_data.name)
    else:
        print("Not enough coins.")
