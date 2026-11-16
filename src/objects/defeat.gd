extends Control

func _ready():
	$VBoxContainer/NextButton.pressed.connect(_on_menu_pressed)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)

func _on_menu_pressed():
	get_tree().change_scene_to_file("res://src/objects/main_menu.tscn")
