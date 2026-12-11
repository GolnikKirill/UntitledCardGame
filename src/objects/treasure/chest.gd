extends Control

@export var chest_music: AudioStream

func _ready():
	MusicManager.play_music(chest_music, 1.0)
	$OpenButton.pressed.connect(_on_open_pressed)

func _on_open_pressed():
	DataManager.chest_rewards.clear()
	print("Сундук открыт! Генерируем карты...")
	
	for i in range(3):
		var new_card_data = {
			"element": randi_range(0, 5), # 0-3 базовые, 4-Жизнь, 5-Смерть
			"power": randi_range(10, 50)
		}
		DataManager.chest_rewards.append(new_card_data)
		print("Сгенерирована карта: элемент ", new_card_data["element"], ", сила ", new_card_data["power"])
		
	get_tree().change_scene_to_file(FilePath.CHEST_REWARD)
