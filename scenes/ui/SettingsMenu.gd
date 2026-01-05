extends Control

# SettingsMenu.gd

func _ready():
    # Initialization logic for the settings menu
    pass

func _on_back_button_pressed():
    # Logic to return to the previous menu (main menu or pause menu)
    get_parent().show() # Assuming the parent is the menu that opened the settings
    queue_free() # Destroy the settings menu instance

func _on_volume_slider_value_changed(value):
    # Logic to adjust the master volume
    AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), linear_to_db(value))

func _on_fullscreen_check_button_toggled(toggled_on):
    # Logic to toggle fullscreen mode
    if toggled_on:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
    else:
        DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
