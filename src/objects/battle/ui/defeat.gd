extends Control

@export var defeat_music: AudioStream
@onready var vbox = $VBoxContainer

var is_clicked: bool = false

func _ready():
	MusicManager.play_music(defeat_music, 1.0)
	$VBoxContainer/MenuButton.pressed.connect(_on_menu_pressed)
	$VBoxContainer/RestartButton.pressed.connect(_on_reset_pressed)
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
	
func _on_menu_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
	# Сбрасываем мертвый забег и переходим в главное меню (или на карту с 1-й комнаты)
	DataManager.reset_run()
	get_tree().change_scene_to_file(FilePath.MAIN_MENU)

func _on_reset_pressed() -> void:
	if is_clicked: return
	is_clicked = true

	# Полный сброс забега (ХП -> 40, комната -> 1, колода и артефакты очищаются)
	DataManager.reset_run()
	DataManager.init_starting_cards() # Сразу генерируем новую стартовую колоду
	
	# Отправляем на карту (с 1-й комнаты) или сразу в первый бой
	get_tree().change_scene_to_file(FilePath.GAME_MAP)

		
func _on_opt_pressed():
	if is_clicked: return
	is_clicked = true
	print("Возврат на карту...")
	get_tree().change_scene_to_file(FilePath.OPTIONS_SCENE)
