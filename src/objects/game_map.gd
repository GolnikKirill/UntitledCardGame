extends Node2D

# ============ ПУТИ К СЦЕНАМ ============
const SCENE_BATTLE = "res://src/objects/battle.tscn"
const SCENE_FORGE  = "res://src/objects/forge.tscn"
const SCENE_CHEST  = "res://src/objects/chest.tscn"
const SCENE_MENU   = "res://src/objects/main_menu.tscn"

# ============ УЗЛЫ ============
@onready var rooms_container = $UI/ScrollContainer/MarginContainer/RoomsContainer
@onready var back_button = $UIT/BackButton

@export var game_map_music: AudioStream

# ============ СТАРТ ============
func _ready():
	print("=== GameMap запущена ===")
	print("RoomsContainer: ", rooms_container)
	print("BackButton: ", back_button)
	
	MusicManager.play_music(game_map_music, 1.5)
	
	if back_button:
		if not back_button.pressed.is_connected(_on_back_button_pressed):
			back_button.pressed.connect(_on_back_button_pressed)
	
	# Фикс дюпа: генерируем карту только ОДИН раз
	if DataManager.saved_map_layout.is_empty():
		DataManager.saved_map_layout = generate_rooms()
	
	var room_scenes = DataManager.saved_map_layout
	
	if rooms_container:
		var buttons = rooms_container.get_children()
		print("Найдено кнопок: ", buttons.size())
		
		for node in buttons:
			var actual_button = node
			if node is MarginContainer:
				actual_button = node.get_child(0)
			
			var room_number = _get_room_number_from_name(actual_button.name)
			if room_number == -1:
				continue
			
			if room_scenes.has(room_number):
				# --- Определяем сложность ---
				var enemy_tier = 1
				var min_lvl = 1
				var max_lvl = 1
				var min_count = 1
				var max_count = 1
				
				match room_number:
					1: 
						enemy_tier = 1; min_lvl = 1; max_lvl = 1; min_count = 1; max_count = 1
					2: 
						enemy_tier = 1; min_lvl = 1; max_lvl = 1; min_count = 1; max_count = 2
					4, 5: 
						enemy_tier = 1; min_lvl = 1; max_lvl = 2; min_count = 2; max_count = 2
					7, 9: 
						enemy_tier = 1; min_lvl = 2; max_lvl = 3; min_count = 2; max_count = 2
					11:   
						enemy_tier = 3; min_lvl = 4; max_lvl = 4; min_count = 1; max_count = 1 
				
																				# --- ЛОГИКА БЛОКИРОВКИ И СКРЫТИЯ ---
				var is_locked = false
				var is_hidden = false
				
				# 1. ПРОВЕРКА НА ПРОГРЕСС: Если комната дальше, чем открытый уровень — скрываем
				if room_number > DataManager.unlocked_level:
					is_hidden = true
				else:
					# 2. ЕСЛИ КОМНАТА ОТКРЫТА, проверяем её состояние
					
					# Если это сундук и мы его уже посещали — блокируем
					if room_scenes[room_number] == SCENE_CHEST:
						if room_number in DataManager.visited_chests:
							is_locked = true
							
					# Кузница НЕ БЛОКИРУЕТСЯ, если она открыта.
					# Бой тоже не блокируется (можно переигрывать).
				
				# Применяем скрытие
				if is_hidden:
					actual_button.visible = false
					continue
				
				# Применяем блокировку (серый цвет)
				if is_locked:
					actual_button.disabled = true
					actual_button.modulate = Color(0.5, 0.5, 0.5, 1)
					continue
				# -------------------------
				
				actual_button.pressed.connect(
					_on_room_pressed.bind(room_scenes[room_number], room_number, enemy_tier, min_lvl, max_lvl, min_count, max_count)
				)
				print("Кнопка %s -> комната %d" % [actual_button.name, room_number])
				
				
												# --- ПОДМЕНА ИКОНКИ ДЛЯ КУЗНИЦЫ И СУНДУКА ---
			if room_scenes[room_number] == SCENE_FORGE:
				actual_button.icon = load("res://src/sprites/UI/icons/upgrade_icon.png")
			elif room_scenes[room_number] == SCENE_CHEST:
				actual_button.icon = load("res://src/sprites/UI/icons/treasure_icon.png")
			# ---------------------------------------------

func _get_room_number_from_name(node_name: String) -> int:
	var digits = ""
	for c in node_name:
		if c >= "0" and c <= "9":
			digits += c
	if digits == "":
		return -1
	return int(digits)

func generate_rooms() -> Dictionary:
	var rooms = {
		1: SCENE_BATTLE, 2: SCENE_BATTLE, 3: null,
		4: SCENE_BATTLE, 5: SCENE_BATTLE, 6: null,
		7: SCENE_BATTLE, 8: null, 9: SCENE_BATTLE,
		10: null, 11: SCENE_BATTLE,
	}
	
	var random_pool = [SCENE_FORGE, SCENE_FORGE, SCENE_CHEST, SCENE_CHEST]
	random_pool.shuffle()
	
	var slots = [3, 6, 8, 10]
	for i in range(slots.size()):
		rooms[slots[i]] = random_pool[i]
	
	return rooms

func _on_room_pressed(scene_path: String, room_number: int, tier: int = 1, min_l: int = 1, max_l: int = 2, min_c: int = 1, max_c: int = 1):
	DataManager.battle_room_number = room_number 
	print(">>> Открывается комната %d (путь: %s)" % [room_number, scene_path])
	
	if scene_path == SCENE_BATTLE:
		DataManager.battle_tier = tier
		DataManager.battle_min_lvl = min_l
		DataManager.battle_max_lvl = max_l
		DataManager.battle_min_enemies = min_c
		DataManager.battle_max_enemies = max_c
	
	# --- ЛОГИКА КУЗНИЦЫ: Даем прокачки и ОТКРЫВАЕМ СЛЕДУЮЩИЙ УРОВЕНЬ ---
	if scene_path == SCENE_FORGE:
		if not room_number in DataManager.visited_forges:
			var charges = randi_range(2, 4)
			DataManager.total_upgrade_charges += charges
			DataManager.visited_forges.append(room_number)
			print("Кузница дала ", charges, " прокачек! Теперь в запасе: ", DataManager.total_upgrade_charges)
		else:
			print("Ты уже забирал прокачки из этой кузницы. Остаток в запасе: ", DataManager.total_upgrade_charges)
			
		# Открываем следующий уровень
		if room_number >= DataManager.unlocked_level:
			DataManager.unlocked_level = room_number + 1
			print("Посещена кузница ", room_number, ". Открыта следующая комната: ", DataManager.unlocked_level)
		
	# --- ЛОГИКА СУНДУКА: Помечаем посещенным и ОТКРЫВАЕМ СЛЕДУЮЩИЙ УРОВЕНЬ ---
	if scene_path == SCENE_CHEST:
		DataManager.visited_chests.append(room_number)
		
		# Открываем следующий уровень
		if room_number >= DataManager.unlocked_level:
			DataManager.unlocked_level = room_number + 1
			print("Посещен сундук ", room_number, ". Открыта следующая комната: ", DataManager.unlocked_level)
		
	MusicManager.fade_out_and_stop(1.0)
	await SceneTransition.change_scene(scene_path)

func _on_back_button_pressed():
	MusicManager.fade_out_and_stop(1.0)
	await SceneTransition.change_scene(SCENE_MENU)
	
func _on_options_pressed():
	var options_scene = load("res://options.tscn").instantiate()
	add_child(options_scene)
	options_scene.open_settings()
