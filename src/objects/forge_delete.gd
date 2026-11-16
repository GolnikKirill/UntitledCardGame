extends Control

const CARD_SCENE = preload("res://src/objects/card.tscn")
var selected_card_info: Dictionary = {}
var selected_visual_card: Control = null
var mouse_start_pos: Vector2 = Vector2.ZERO

func _ready():
	$BackButton.pressed.connect(_on_back_pressed)
	$VBoxContainer/UpgradeButton.pressed.connect(_on_delete_pressed)
	
	# Настраиваем кнопку под удаление
	$VBoxContainer/UpgradeButton.text = "DELETE"
	$VBoxContainer/UpgradeButton.visible = false
	
	load_all_cards()

func load_all_cards():
	# Очищаем сетку (путь БЕЗ CenterContainer)
	for child in $VBoxContainer/ScrollContainer/CardGrid.get_children():
		child.queue_free()
		
	# Карты из колоды
	for i in range(DataManager.active_deck_data.size()):
		var vis = CARD_SCENE.instantiate()
		vis.element = DataManager.active_deck_data[i]["element"]
		vis.power = DataManager.active_deck_data[i]["power"]
		$VBoxContainer/ScrollContainer/CardGrid.add_child(vis)
		vis.show()
		vis.gui_input.connect(_on_card_clicked.bind("deck", i, vis))
		
	# Карты из коллекции
	for i in range(DataManager.collection_data.size()):
		var vis = CARD_SCENE.instantiate()
		vis.element = DataManager.collection_data[i]["element"]
		vis.power = DataManager.collection_data[i]["power"]
		$VBoxContainer/ScrollContainer/CardGrid.add_child(vis)
		vis.show()
		vis.gui_input.connect(_on_card_clicked.bind("collection", i, vis))

func update_ui():
	if selected_card_info.is_empty():
		$VBoxContainer/UpgradeButton.visible = false
		return
		
	$VBoxContainer/UpgradeButton.visible = true
	var total_cards = DataManager.active_deck_data.size() + DataManager.collection_data.size()
	$VBoxContainer/UpgradeButton.disabled = total_cards <= 5

func _on_card_clicked(event: InputEvent, type: String, index: int, visual_node: Control):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.is_pressed():
			mouse_start_pos = event.position
		else:
			if mouse_start_pos.distance_to(event.position) < 10:
				if is_instance_valid(selected_visual_card):
					selected_visual_card.modulate = Color(1, 1, 1, 1)
					
				selected_card_info = {"type": type, "index": index}
				selected_visual_card = visual_node
				selected_visual_card.modulate = Color(1.2, 1.2, 0.8, 1) 
				update_ui()

func _on_delete_pressed():
	if selected_card_info.is_empty(): return
	
	var type = selected_card_info["type"]
	var index = selected_card_info["index"]
	
	if type == "deck":
		if DataManager.active_deck_data.size() - 1 < 5:
			if DataManager.collection_data.size() > 0:
				var r_idx = randi() % DataManager.collection_data.size()
				var replacement = DataManager.collection_data[r_idx]
				
				DataManager.active_deck_data.remove_at(index)
				DataManager.active_deck_data.append(replacement)
				DataManager.collection_data.remove_at(r_idx)
				print("Заменено картой из коллекции!")
			else:
				print("Нельзя удалить (мало карт и коллекция пуста)!")
				return
		else:
			DataManager.active_deck_data.remove_at(index)
			print("Удалено из колоды!")
			
	else:
		DataManager.collection_data.remove_at(index)
		print("Удалено из коллекции!")
		
	selected_card_info = {}
	selected_visual_card = null
	load_all_cards()
	update_ui()

func _on_back_pressed():
	get_tree().change_scene_to_file("res://src/objects/forge.tscn")
