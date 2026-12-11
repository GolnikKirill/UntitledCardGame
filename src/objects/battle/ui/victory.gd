extends Control

@export var victory_music: AudioStream
@onready var vbox = $VBoxContainer

var is_clicked: bool = false

func _ready():
	MusicManager.play_music(victory_music, 1.0)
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
	
func _on_map_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
	MusicManager.fade_out_and_stop(0.5)
	SceneTransition.change_scene(FilePath.GAME_MAP)


func _on_con_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
	var next_level = DataManager.current_room_number + 1
	
	if next_level <= 11:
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
		
		DataManager.battle_room_number = next_level
		DataManager.battle_tier = enemy_tier
		DataManager.battle_min_lvl = min_lvl
		DataManager.battle_max_lvl = max_lvl
		DataManager.battle_min_enemies = min_count
		DataManager.battle_max_enemies = max_count
		
		# Запускаем наезд камеры в проем двери с переходом в следующую битву!
		var battle_scene = get_tree().current_scene
		if battle_scene and battle_scene.has_method("play_door_transition"):
			battle_scene.play_door_transition(FilePath.BATTLE_SCENE)
		else:
			SceneTransition.change_scene(FilePath.BATTLE_SCENE)
	else:
		# После победы над боссом (11 уровень) выходим в главное меню через переход
		MusicManager.fade_out_and_stop(0.5)
		SceneTransition.change_scene(FilePath.MAIN_MENU)

		
func _on_opt_pressed():
	if is_clicked: return
	is_clicked = true
	print("Возврат на карту...")
	get_tree().change_scene_to_file(FilePath.OPTIONS_SCENE)
