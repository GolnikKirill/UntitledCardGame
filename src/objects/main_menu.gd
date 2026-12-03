extends Control

@onready var start_button = $CenterContainer/VBoxContainer/StartButton
@onready var options_button = $CenterContainer/VBoxContainer/OptionsButton
@onready var quit_button = $CenterContainer/VBoxContainer/QuitButton

@export var menu_music: AudioStream

func _ready():
	print("=== Главное меню загружено ===")
	
	MusicManager.play_music(menu_music, 1.5)
	
	if start_button:
		start_button.pressed.connect(_on_start_pressed)
	if options_button:
		options_button.pressed.connect(_on_options_pressed)
	if quit_button:
		quit_button.pressed.connect(_on_quit_pressed)
	if DataManager:
		DataManager.init_starting_cards()

func _on_start_pressed():
	#print("Нажата кнопка Start")
	MusicManager.fade_out_and_stop(1.0)
	await SceneTransition.change_scene("res://src/objects/game_map.tscn")

func _on_options_pressed():
	var options_scene = load("res://options.tscn").instantiate()
	add_child(options_scene)
	options_scene.open_settings()

func _on_quit_pressed():
	MusicManager.fade_out_and_stop(1.0)
	#print("Нажата кнопка Quit")
	await SceneTransition.quit_game()
	get_tree().quit()
	
	
