extends Control

@onready var vbox = $VBoxContainer

var is_clicked: bool = false

func _ready():
	# Подключаем оставшуюся кнопку
	$VBoxContainer/MenuButton.pressed.connect(_on_map_pressed)
	$VBoxContainer/ContinueButton.pressed.connect(_on_con_pressed)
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
	
	# Берем номер текущей комнаты и прибавляем 1
	var next_level = DataManager.current_room_number + 1
	
	# Если следующий уровень существует (до 11)
	if next_level <= 11:
		# Настраиваем данные для следующего боя
		var enemy_tier = 1
		var min_lvl = 1
		var max_lvl = 1
		var min_count = 1
		var max_count = 1
		
		match next_level:
			1: enemy_tier = 1; min_lvl = 1; max_lvl = 1; min_count = 1; max_count = 1
			2: enemy_tier = 1; min_lvl = 1; max_lvl = 1; min_count = 1; max_count = 2
			4, 5: enemy_tier = 1; min_lvl = 1; max_lvl = 2; min_count = 2; max_count = 2
			7, 9: enemy_tier = 1; min_lvl = 2; max_lvl = 3; min_count = 2; max_count = 2
			11: enemy_tier = 3; min_lvl = 4; max_lvl = 4; min_count = 1; max_count = 1
		
		# Сохраняем данные для битвы
		DataManager.battle_room_number = next_level
		DataManager.battle_tier = enemy_tier
		DataManager.battle_min_lvl = min_lvl
		DataManager.battle_max_lvl = max_lvl
		DataManager.battle_min_enemies = min_count
		DataManager.battle_max_enemies = max_count
		
		# Запускаем следующий бой
		print("Переход на уровень ", next_level)
		get_tree().change_scene_to_file("res://src/objects/battle.tscn")
	else:
		# Если прошли 11 уровень (босса) — в главное меню (или титры)
		print("Игра пройдена! Возврат в меню.")
		get_tree().change_scene_to_file("res://src/objects/main_menu.tscn")
		
func _on_opt_pressed():
	if is_clicked: return
	is_clicked = true
	print("Возврат на карту...")
	get_tree().change_scene_to_file("res://options.tscn")
