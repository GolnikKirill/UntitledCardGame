extends Control

var is_clicked: bool = false

func _ready():
	# Подключаем оставшуюся кнопку
	$VBoxContainer/MenuButton.pressed.connect(_on_map_pressed)

func _on_map_pressed():
	if is_clicked: return
	is_clicked = true
	print("Возврат на карту...")
	# Возвращаемся на карту, где открыт следующий уровень
	get_tree().change_scene_to_file("res://src/objects/game_map.tscn")
