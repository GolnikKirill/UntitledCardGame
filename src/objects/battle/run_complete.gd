## Финальный экран завершения забега (после победы в 11-й комнате).
## Показывает итоги забега и предлагает перейти в Игру+ или выйти в главное меню.
extends Control

@export var victory_music: AudioStream

@onready var vbox: VBoxContainer = $CenterContainer/VBoxContainer
@onready var title_label: Label = $CenterContainer/VBoxContainer/TitleLabel
@onready var stats_label: Label = $CenterContainer/VBoxContainer/StatsLabel
@onready var debuff_label: Label = $CenterContainer/VBoxContainer/DebuffWarning
@onready var ng_plus_btn: Button = $CenterContainer/VBoxContainer/NgPlusButton
@onready var menu_btn: Button = $CenterContainer/VBoxContainer/MainMenuButton

var is_clicked: bool = false

func _ready() -> void:
	if victory_music:
		MusicManager.play_music(victory_music, 1.0, false)
		
	ng_plus_btn.pressed.connect(_on_ng_plus_pressed)
	menu_btn.pressed.connect(_on_menu_pressed)
	
	_update_summary_text()
	_play_appear_animation()

func _update_summary_text() -> void:
	var cleared_cycle: int = DataManager.ng_plus_cycle + 1
	var next_cycle: int = cleared_cycle + 1
	
	title_label.text = "КРУГ %d ПРОЙДЕН!" % cleared_cycle
	stats_label.text = "Уровень: %d  |  Карт: %d  |  Артефактов: %d" % [
		DataManager.current_player_level,
		DataManager.active_deck_data.size(),
		DataManager.player_artifacts.size()
	]
	
	var next_def_penalty: int = next_cycle * 5
	debuff_label.text = "Игра+ (Круг %d): враги значительно сильнее, базовый блок ослаблен на %d%%." % [
		next_cycle,
		next_def_penalty
	]
	ng_plus_btn.text = "ИГРА+ (Круг %d)" % next_cycle

func _play_appear_animation() -> void:
	if not vbox:
		return
	await get_tree().process_frame
	vbox.pivot_offset = vbox.size / 2.0
	vbox.scale = Vector2(0.15, 0.15)
	
	var tween = create_tween()
	tween.tween_property(vbox, "scale", Vector2.ONE, 0.5)\
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

## Запускает следующий круг (Игру+) с переходом на обновленную карту.
func _on_ng_plus_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
	DataManager.start_next_ng_plus_cycle()
	MusicManager.fade_out_and_stop(0.5)
	
	var battle_scene = get_tree().current_scene
	if battle_scene and battle_scene.has_method("play_door_transition"):
		battle_scene.play_door_transition(FilePath.GAME_MAP)
	else:
		SceneTransition.change_scene(FilePath.GAME_MAP)

## Завершает забег, сбрасывает прогресс и возвращает в главное меню.
func _on_menu_pressed() -> void:
	if is_clicked: return
	is_clicked = true
	
	DataManager.reset_run()
	MusicManager.fade_out_and_stop(0.5)
	SceneTransition.change_scene(FilePath.MAIN_MENU)
