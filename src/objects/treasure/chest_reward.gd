#chest_reward

extends Control

@export var chestopen_music: AudioStream

const CARD_SCENE = preload(FilePath.CARD_SCENE)
var selected_index: int = -1
var card_taken: bool = false # Флаг, что карту уже забрали

func _ready():
	MusicManager.play_music(chestopen_music, 1.0)
	$ConfirmButton.pressed.connect(_on_confirm_pressed)
	$InventoryButton.pressed.connect(_on_inventory_pressed)

	
	# В начале видна только кнопка назад и скрыта инвентарь
	$ConfirmButton.visible = false
	$InventoryButton.visible = false
	
	load_rewards()

func load_rewards():
	for child in $HBoxContainer.get_children():
		child.queue_free()
		
	for i in range(DataManager.chest_rewards.size()):
		var data = DataManager.chest_rewards[i]
		var vis = CARD_SCENE.instantiate()
		vis.element = data["element"]
		vis.power = data["power"]
		
		$HBoxContainer.add_child(vis)
		vis.show()
		vis.gui_input.connect(_on_card_clicked.bind(i))
		print("Карта добавлена. Позиция: ", vis.position, " Размер: ", vis.size)

func _on_card_clicked(event: InputEvent, index: int):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.is_pressed():
		# Если карту уже забрали — не даем менять выбор
		if card_taken: return
		
		selected_index = index
		
		for i in range($HBoxContainer.get_child_count()):
			if i == index:
				$HBoxContainer.get_child(i).modulate = Color(1.2, 1.2, 0.8, 1)
			else:
				$HBoxContainer.get_child(i).modulate = Color(1, 1, 1, 1)
				
		$ConfirmButton.visible = true
		$InventoryButton.visible = false

func _on_confirm_pressed():
	if selected_index != -1 and not card_taken:
		# Добавляем в коллекцию
		DataManager.collection_data.append(DataManager.chest_rewards[selected_index])
		print("Карта добавлена в коллекцию!")
		
		# Меняем кнопки
		card_taken = true
		$ConfirmButton.visible = false
		$InventoryButton.visible = true # Показываем инвентарь
		
		# Делаем карты неактивными (чтобы нельзя было выбрать другую)
		for child in $HBoxContainer.get_children():
			child.modulate = Color(1, 1, 1, 1) # Снимаем выделение

func _on_inventory_pressed():
	# Переходим в инвентарь
	get_tree().change_scene_to_file(FilePath.INVENTORY)

func _on_back_pressed():
	# Если карту забрали — возвращаем на карту
	# Если не забрали — тоже на карту (карта сгорит)
	get_tree().change_scene_to_file(FilePath.GAME_MAP)
