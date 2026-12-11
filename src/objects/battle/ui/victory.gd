extends Control

@export var victory_music: AudioStream
@onready var vbox: VBoxContainer = $VBoxContainer

var is_clicked: bool = false

func _ready() -> void:
	if victory_music:
		MusicManager.play_music(victory_music, 1.0, false) # false — фанфара победы играет 1 раз без зацикливания
		
	$VBoxContainer/MenuButton.pressed.connect(_on_map_pressed)
	$VBoxContainer/ContinueButton.pressed.connect(_on_con_pressed)
	$VBoxContainer/OptionsButton.pressed.connect(_on_opt_pressed)
	
	if vbox:
		vbox.scale = Vector2(0.1, 0.1)
		vbox.pivot_offset = vbox.size / 2.0
		
		var tween = create_tween()
		tween.tween_property(vbox, "scale", Vector2(1, 1), 0.5)\
			.set_trans(Tween.TRANS_BOUNCE)\
			.set_ease(Tween.EASE_OUT)

## Кнопка "Выйти в меню": в обычных комнатах возвращает на карту,
## а после победы над боссом (11 комната) завершает забег и уходит в главное меню.
func _on_map_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
	MusicManager.fade_out_and_stop(0.5)
	if DataManager.current_room_number >= 11:
		DataManager.reset_run()
		SceneTransition.change_scene(FilePath.MAIN_MENU)
	else:
		SceneTransition.change_scene(FilePath.GAME_MAP)

## Кнопка "Продолжить": ведет на карту с анимацией входа в дверь,
## а после победы над боссом (11 комната) запускает Игру+ (следующий круг).
func _on_con_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
		
	MusicManager.fade_out_and_stop(0.5)
	var battle_scene = get_tree().current_scene
	if battle_scene and battle_scene.has_method("play_door_transition"):
		battle_scene.play_door_transition(FilePath.GAME_MAP)
	else:
		SceneTransition.change_scene(FilePath.GAME_MAP)

## Открывает настройки поверх экрана победы, не сбрасывая текущую сцену.
func _on_opt_pressed() -> void:
	if is_clicked: return
	DataManager.open_settings()
