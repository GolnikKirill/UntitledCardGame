extends Control

@onready var vbox = $VBoxContainer

var is_clicked: bool = false

func _ready():
	# Подключаем оставшуюся кнопку
	$VBoxContainer/MenuButton.pressed.connect(_on_map_pressed)
	$VBoxContainer/RestartButton.pressed.connect(_on_con_pressed)
	$VBoxContainer/OptionsButton.pressed.connect(_on_opt_pressed)
	
	if vbox:
		# Начинаем с нулевого масштаба (панель не видна)
		vbox.scale = Vector2(0.1, 0.1)
		# Устанавливаем точку масштабирования в центр панели
		vbox.pivot_offset = vbox.size / 2
		
		# Создаем анимацию
		var tween = create_tween()
		tween.tween_property(vbox, "scale", Vector2(1, 1), 0.5)\
			.set_trans(Tween.TRANS_BOUNCE)\
			.set_ease(Tween.EASE_OUT)
	
func _on_map_pressed():
	if is_clicked: return
	is_clicked = true
	print("Возврат на карту...")
	# Возвращаемся на карту, где открыт следующий уровень
	get_tree().change_scene_to_file("res://src/objects/game_map.tscn")
	
func _on_con_pressed():
	if is_clicked: return
	is_clicked = true

	# Берем номер текущей комнатs
	var next_level = DataManager.current_room_number
	print("Переход на уровень ", next_level)
	get_tree().change_scene_to_file("res://src/objects/battle.tscn")

		
func _on_opt_pressed():
	if is_clicked: return
	is_clicked = true
	print("Возврат на карту...")
	get_tree().change_scene_to_file("res://options.tscn")
