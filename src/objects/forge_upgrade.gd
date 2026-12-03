extends Control

const CARD_SCENE = preload("res://src/objects/card.tscn")
var selected_card_info: Dictionary = {}
var selected_visual_card: Control = null
var mouse_start_pos: Vector2 = Vector2.ZERO

func _ready():
	# Подключаем кнопку Назад (она у вас в корне сцены)
	$BackButton.pressed.connect(_on_back_pressed)
	
	# Подключаем кнопку Прокачки (она внутри VBoxContainer)
	$VBoxContainer/UpgradeButton.pressed.connect(_on_upgrade_pressed)
	
	# Кнопка прокачки скрыта, пока карта не выбрана
	$VBoxContainer/UpgradeButton.visible = false
	
	# Загружаем карты
	load_all_cards()

func load_all_cards():
	# Очищаем сетку от старых карт
	for child in $VBoxContainer/ScrollContainer/CardGrid.get_children():
		child.queue_free()
		
	# 1. Загружаем карты из КОЛОДЫ
	for i in range(DataManager.active_deck_data.size()):
		var vis = CARD_SCENE.instantiate()
		vis.element = DataManager.active_deck_data[i]["element"]
		vis.power = DataManager.active_deck_data[i]["power"]
		$VBoxContainer/ScrollContainer/CardGrid.add_child(vis)
		vis.show()
		# Передаем тип "deck" и индекс
		vis.gui_input.connect(_on_card_clicked.bind("deck", i, vis))
		
	# 2. Загружаем карты из КОЛЛЕКЦИИ
	for i in range(DataManager.collection_data.size()):
		var vis = CARD_SCENE.instantiate()
		vis.element = DataManager.collection_data[i]["element"]
		vis.power = DataManager.collection_data[i]["power"]
		$VBoxContainer/ScrollContainer/CardGrid.add_child(vis)
		vis.show()
		# Передаем тип "collection" и индекс
		vis.gui_input.connect(_on_card_clicked.bind("collection", i, vis))

func update_ui():
	# Если ничего не выбрано — прячем кнопку прокачки
	if selected_card_info.is_empty():
		$VBoxContainer/UpgradeButton.visible = false
		return
		
	# Если выбрано — показываем кнопку
	$VBoxContainer/UpgradeButton.visible = true
	$VBoxContainer/UpgradeButton.disabled = DataManager.total_upgrade_charges <= 0
	$VBoxContainer/UpgradeButton.text = "UPGRADE (%d left)" % DataManager.total_upgrade_charges

func _on_card_clicked(event: InputEvent, type: String, index: int, visual_node: Control):
	# Обрабатываем только левую кнопку мыши/палец
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			# Запоминаем точку нажатия
			mouse_start_pos = event.position
		else:
			# Если сдвинули мышь меньше, чем на 10 пикселей — это КЛИК, а не свайп
			if mouse_start_pos.distance_to(event.position) < 10:
				
				# Снимаем выделение со старой карты
				if is_instance_valid(selected_visual_card):
					selected_visual_card.modulate = Color(1, 1, 1, 1)
					
				# Запоминаем новую
				selected_card_info = {"type": type, "index": index}
				selected_visual_card = visual_node
				
				# Подсвечиваем новую (желтоватый оттенок)
				selected_visual_card.modulate = Color(1.2, 1.2, 0.8, 1) 
				update_ui()

func _on_upgrade_pressed():
	# Проверки на всякий случай
	if selected_card_info.is_empty() or DataManager.total_upgrade_charges <= 0:
		return
		
	var type = selected_card_info["type"]
	var index = selected_card_info["index"]
	
	# Увеличиваем силу карты в DataManager
	if type == "deck":
		DataManager.active_deck_data[index]["power"] += 10
	else:
		DataManager.collection_data[index]["power"] += 10
		
	# Тратим одну прокачку
	DataManager.total_upgrade_charges -= 1
	print("Карта прокачана! Осталось прокачек: ", DataManager.total_upgrade_charges)
	
	# Сбрасываем выбор и перезагружаем сетку
	selected_card_info = {}
	selected_visual_card = null
	load_all_cards()
	update_ui()

func _on_back_pressed():
	# Возвращаемся в главное меню кузницы
	get_tree().change_scene_to_file("res://src/objects/forge.tscn")
