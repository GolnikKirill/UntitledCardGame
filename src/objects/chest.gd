extends Control

const CARD_SCENE = preload("res://src/objects/card.tscn")

func _ready():
	$OpenButton.pressed.connect(_on_open_pressed)

func _on_open_pressed():
	DataManager.chest_rewards.clear()
	
	# Генерируем 3 случайные карты
	for i in range(3):
		var new_card_data = {
			"element": randi_range(0, 5), # 0-3 базовые, 4-Жизнь, 5-Смерть
			"power": randi_range(1, 5)
		}
		DataManager.chest_rewards.append(new_card_data)
		
	get_tree().change_scene_to_file("res://src/objects/chest_reward.tscn")
