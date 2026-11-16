extends Control

const CARD_SCENE = preload("res://src/objects/card.tscn")

func _ready():
	# Кнопка Назад (проверяем, существует ли она, чтобы не было ошибок)
	if has_node("BackButton"):
		$BackButton.pressed.connect(_on_back_pressed)
	# Загружаем карты на экран
	load_all_cards()
	

func load_all_cards():
	# Очищаем контейнеры от старых карт
	for child in $MainLayout/TopPanel/VBoxContainer/ScrollContainer/DeckGrid.get_children():
		child.queue_free()
	for child in $MainLayout/BottomPanel/VBoxContainer/BottomScroll/CollectionGrid.get_children():
		child.queue_free()
		
	# Загружаем верхнюю колоду
	for data in DataManager.active_deck_data:
		var vis_card = CARD_SCENE.instantiate()
		vis_card.element = data["element"]
		vis_card.power = data["power"]
		vis_card.set_meta("is_in_deck", true) # Помечаем, что карта из колоды
		$MainLayout/TopPanel/VBoxContainer/ScrollContainer/DeckGrid.add_child(vis_card)
		vis_card.show()
		
	# Загружаем нижнюю коллекцию
	for data in DataManager.collection_data:
		var vis_card = CARD_SCENE.instantiate()
		vis_card.element = data["element"]
		vis_card.power = data["power"]
		vis_card.set_meta("is_in_deck", false) # Помечаем, что карта из коллекции
		$MainLayout/BottomPanel/VBoxContainer/BottomScroll/CollectionGrid.add_child(vis_card)
		vis_card.show()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://src/objects/game_map.tscn")

# --- ЛОГИКА ПРИЕМА КАРТ (Drop) ---
# Эта функция позволяет верхней панели принимать карты
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) == TYPE_DICTIONARY and data.has("card_node"):
		return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var card = data["card_node"]
	var was_in_deck = data["is_in_deck"]
	
	# Если карту тащат из коллекции в колоду
	if not was_in_deck:
		card.get_parent().remove_child(card)
		$MainLayout/TopPanel/VBoxContainer/ScrollContainer/DeckGrid.add_child(card)
		card.set_meta("is_in_deck", true)
		print("Карта перемещена в колоду")

func update_data_from_ui():
	DataManager.active_deck_data.clear()
	DataManager.collection_data.clear()
	
	for card in $MainLayout/TopPanel/VBoxContainer/ScrollContainer/DeckGrid.get_children():
		DataManager.active_deck_data.append({"element": card.element, "power": card.power})
		
	for card in $MainLayout/BottomPanel/VBoxContainer/BottomScroll/CollectionGrid.get_children():
		DataManager.collection_data.append({"element": card.element, "power": card.power})
	print("Карты сохранены в DataManager!")
