extends Control

@onready var main_menu: Control = %MainMenu
@onready var loading_screen: Control = %LoadingScreen
@onready var pause_menu: Control = %PauseMenu

@onready var enter_button: Button = %EnterButton
@onready var quit_button: Button = %QuitButton
@onready var resume_button: Button = %ResumeButton
@onready var exit_button: Button = %ExitButton

enum State { MAIN_MENU, LOADING, IN_GAME, PAUSE_MENU }
var state: State

signal game_entered
signal game_exited
signal game_paused
signal game_unpaused


func _ready() -> void:
	enter_button.pressed.connect(_on_enter_pressed)
	resume_button.pressed.connect(_on_resume_pressed)
	exit_button.pressed.connect(_on_exit_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	GameEvents.world_generated.connect(_on_world_generated)

	_change_state(State.MAIN_MENU)


func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

	if event.is_action_pressed("pause"):
		_on_pause_pressed()

	if event.is_action_pressed("ui_cancel") and state == State.PAUSE_MENU:
		game_unpaused.emit()
		_change_state(State.IN_GAME)


func _on_enter_pressed() -> void:
	game_entered.emit()
	_change_state(State.LOADING)


func _on_world_generated() -> void:
	_change_state(State.IN_GAME)


func _on_pause_pressed() -> void:
	if state == State.IN_GAME:
		_change_state(State.PAUSE_MENU)
	elif state == State.PAUSE_MENU:
		game_unpaused.emit()
		_change_state(State.IN_GAME)


func _on_resume_pressed() -> void:
	game_unpaused.emit()
	_change_state(State.IN_GAME)


func _on_exit_pressed() -> void:
	game_exited.emit()
	_change_state(State.MAIN_MENU)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _change_state(new_state: State) -> void:
	_hide_all_menus()

	state = new_state
	match state:
		State.MAIN_MENU:
			main_menu.show()
			enter_button.grab_focus()
		State.LOADING:
			loading_screen.show()
		State.IN_GAME:
			pass
		State.PAUSE_MENU:
			game_paused.emit()
			pause_menu.show()
			resume_button.grab_focus()


func _hide_all_menus() -> void:
	main_menu.hide()
	loading_screen.hide()
	pause_menu.hide()
