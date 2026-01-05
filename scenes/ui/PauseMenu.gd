extends Control

# PauseMenu.gd

var is_paused = false

func _ready():
    # Ensure the pause menu is hidden by default
    hide()
    # Pause processing when the menu is shown
    set_process(false)

func _input(event):
    # Handle the pause input
    if event.is_action_pressed("pause"):
        toggle_pause()

func toggle_pause():
    is_paused = !is_paused
    
    if is_paused:
        # Show the pause menu
        show()
        set_process(true)
        get_tree().paused = true
        Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
    else:
        # Hide the pause menu
        hide()
        set_process(false)
        get_tree().paused = false
        Input.set_mouse_mode(Input.MOUSE_MODE_HIDDEN)

func _on_resume_button_pressed():
    toggle_pause()

var settings_menu_scene = preload("res://scenes/ui/SettingsMenu.tscn")

func _on_settings_button_pressed():
    # Logic to open the settings menu
    if settings_menu_scene:
        var settings_menu = settings_menu_scene.instantiate()
        if get_tree() and get_tree().root:
            get_tree().root.add_child(settings_menu)
            hide()
        else:
            push_error("PauseMenu: tree root missing, cannot show settings")
    else:
        push_error("PauseMenu: SettingsMenu.tscn missing")

func _on_main_menu_button_pressed():
    # Unpause the game before changing scenes
    get_tree().paused = false
    
    # Return to the main menu
    var game_manager = GameManager
    if game_manager:
        game_manager.return_to_main_menu()

func _on_quit_button_pressed():
    # Unpause the game before quitting
    get_tree().paused = false
    get_tree().quit()
